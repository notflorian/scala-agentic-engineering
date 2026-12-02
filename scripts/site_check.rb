# frozen_string_literal: true

require "json"
require "nokogiri"
require "pathname"
require "set"
require "uri"

directory, catalog, origin, baseurl = ARGV
abort "usage: ruby scripts/site_check.rb SITE CATALOG URL BASEURL" unless ARGV.length == 4

root = Pathname(directory).expand_path
chapters = JSON.parse(File.read(catalog))
locales = JSON.parse(File.read("site/_data/locales.json"))
navigation = JSON.parse(File.read("site/_data/navigation.json"))
last_checked = JSON.parse(File.read("site/_data/last_checked.json"))
groups = navigation.fetch("groups")
topics = navigation.fetch("topics")
errors = []
documents = {}

def normalize(text)
  text.gsub(/\s+/, " ").strip
end

def leaf_keys(value)
  value.flat_map do |key, child|
    child.is_a?(Hash) ? leaf_keys(child).map { |part| "#{key}.#{part}" } : key
  end.sort
end

def rendered_code(container)
  container.css("pre code").map do |node|
    node.ancestors(".language-text").empty? ? node.text : nil
  end
end

def html_file(root, route)
  relative = route.delete_prefix("/")
  root.join(route.end_with?("/") ? relative + "index.html" : relative)
end

def alternatives(chapters, locale_chapter, origin, baseurl)
  equivalents = chapters.to_h do |lang, items|
    peer = items.find { |item| item.fetch("id") == locale_chapter.fetch("id") }
    [lang, origin + baseurl + peer.fetch("url")]
  end
  fallback = locale_chapter.fetch("id") == "home" ? "#{origin}#{baseurl}/" : equivalents.fetch("en")
  equivalents.merge("x-default" => fallback)
end

def make_search_entries(document, lang, page)
  headings = page.fetch("toc")
  container = document.at_css("#guide-text, .chapter-index")
  content = []
  heading = headings.first
  records = []
  save = lambda do
    title = heading.fetch("title").delete("`")
    title = page.fetch("title").delete("`") + " · " + title if heading != headings.first
    records << {lang: lang, url: "#{page.fetch('url')}##{heading.fetch('id')}", title: title,
                text: normalize(content.join(" "))}
  end
  container.element_children.each do |node|
    break if node["id"] == "chapter-index"

    if node.name.match?(/\Ah[1-6]\z/) && headings.any? { |item| item.fetch("id") == node["id"] }
      save.call if node["id"] != heading.fetch("id")
      heading = headings.find { |item| item.fetch("id") == node["id"] }
      content.clear
    else
      content.concat(node.xpath(".//text()").map(&:text))
    end
  end
  save.call
  records
end

# Parse and inventory each document before validating links.
root.glob("**/*.html").each do |path|
  route = "/" + path.relative_path_from(root).to_s.sub(/\Aindex\.html\z|(?<=\/)index\.html\z/, "")
  document = Nokogiri::HTML5(File.read(path), max_errors: 40)
  documents[route] = document
  document.errors.each { |error| errors << "#{route}: #{error.message.lines.first.strip}" }
  duplicates = document.css("[id]").map { |node| node["id"] }.tally.select { |_, count| count > 1 }
  errors << "#{route}: duplicate IDs #{duplicates.keys.join(', ')}" unless duplicates.empty?
end

def check_indexable_head(document, route, canonical, equivalents, errors)
  head = document.at_css("head")
  return errors << "#{route}: missing head" unless head
  errors << "#{route}: missing title or description" if head.at_css("title")&.text.to_s.strip.empty? ||
    head.at_css("meta[name=description]")&.[]("content").to_s.strip.empty?
  errors << "#{route}: invalid canonical" unless head.css("link[rel=canonical]").map { |node| node["href"] } == [canonical]
  alternate_nodes = head.css("link[rel=alternate][hreflang]")
  errors << "#{route}: invalid reciprocal alternates" unless alternate_nodes.size == equivalents.size &&
    alternate_nodes.to_h { |node| [node["hreflang"], node["href"]] } == equivalents
  blocked = head.css("meta[name]").any? do |node|
    node["name"].match?(/\A(?:robots|googlebot|bingbot)\z/i) &&
      node["content"].to_s.match?(/\b(?:noindex|nofollow|none)\b/i)
  end
  errors << "#{route}: indexing or discovery blocked by metadata" if blocked
  errors << "#{route}: unexpected meta refresh" if head.css("meta[http-equiv]").any? do |node|
    node["http-equiv"].casecmp?("refresh")
  end
end

landing = documents.fetch("/")
landing_url = "#{origin}#{baseurl}/"
home_alternates = alternatives(chapters, chapters.fetch("en").first, origin, baseurl)
check_indexable_head(landing, "/", landing_url, home_alternates, errors)
landing_links = landing.css("main a[hreflang]")
expected_links = chapters.transform_values { |items| baseurl + items.first.fetch("url") }
unless landing.at_css("html")["lang"] == "en" && landing.css("main h1").size == 1 &&
       landing_links.size == expected_links.size &&
       landing_links.to_h { |node| [node["hreflang"], node["href"]] } == expected_links &&
       landing_links.all? { |node| node["lang"] == node["hreflang"] && !node.text.strip.empty? }
  errors << "/: landing must link to every localized homepage"
end

reference = File.binread("guide.md")
errors << "French download differs from guide.md" unless root.join("fr/guide.md").binread == reference

required_keys = leaf_keys(locales.fetch("en"))
locales.each do |lang, labels|
  valid_groups = labels.fetch("groups", {}).keys.sort == groups.keys.sort
  valid_topics = labels.fetch("topics", {}).keys.sort == topics.keys.sort
  errors << "#{lang}: missing UI translations" unless leaf_keys(labels) == required_keys && valid_groups && valid_topics
end

recovery = documents.fetch("/404.html").css(".recovery-links a").to_h { |node| [node["hreflang"], node["href"]] }
errors << "/404.html: missing language home links" unless
  recovery == chapters.transform_values { |items| baseurl + items.first.fetch("url") }

search_indexes = {}
expected_sitemap = {landing_url => home_alternates}
chapters.each do |lang, items|
  search_indexes[lang] = []
  errors << "#{lang}: missing Markdown download" if root.join(lang, "guide.md").size.zero?
  nav = items.map { |item| baseurl + item.fetch("url") }

  chapter_urls = nav.drop(1)
  by_id = items.to_h { |item| [item.fetch("id"), baseurl + item.fetch("url")] }
  errors << "#{lang}: navigation groups must include every chapter in order once" unless
    groups.values.flatten.map { |id| by_id[id] } == chapter_urls
  expected_topics = topics.transform_values { |topic| by_id.fetch(topic.fetch("chapter")) }

  items.each_with_index do |item, order|
    route = item.fetch("url")
    document = documents.fetch(route)
    canonical = origin + baseurl + route
    equivalents = alternatives(chapters, item, origin, baseurl)
    expected_sitemap[canonical] = equivalents
    errors << "#{route}: invalid language or main landmark" unless document.at_css("html")["lang"] == lang &&
      document.css("main#main-content").size == 1
    check_indexable_head(document, route, canonical, equivalents, errors)
    if order.zero? && !document.at_css("footer a[href='#{baseurl}/#choose-language']")
      errors << "#{route}: missing link back to the language selector"
    end
    checked = document.css(".last-checked time").map { |node| node["datetime"] }
    errors << "#{route}: last-checked date does not match site/_data/last_checked.json" unless
      checked == [last_checked[item.fetch("id")]].compact
    switch = document.css(".locale-nav a").to_h { |node| [node["hreflang"], origin + node["href"]] }
    errors << "#{route}: locale selector changes chapter" unless switch == equivalents.reject { |key| key == "x-default" }
    nav_nodes = document.css("#chapter-nav a")
    errors << "#{route}: invalid navigation locale" unless nav_nodes.map { |node| node["href"] } == nav &&
      nav_nodes.select { |node| node["aria-current"] == "page" }.map { |node| node["href"] } == [baseurl + route]
    rendered_groups = document.css("#chapter-nav details[data-group]")
    errors << "#{route}: incorrect navigation groups" unless rendered_groups.map { |node| node["data-group"] } == groups.keys &&
      rendered_groups.all? do |node|
        node.css("a").map { |link| link["href"] } == groups.fetch(node["data-group"]).map { |id| by_id[id] } &&
          (!node.at_css('a[aria-current="page"]') || node.key?("open"))
      end

    if order.zero?
      cards = document.css(".topic-grid a[data-topic]")
      errors << "#{route}: incorrect homepage topics" unless cards.size == expected_topics.size &&
        cards.to_h { |link| [link["data-topic"], link["href"]] } == expected_topics
      errors << "#{route}: incorrect homepage chapter index" unless document.css(".home-index a").map { |link| link["href"] } == chapter_urls
    end

    expected_pagination = {}
    expected_pagination["prev"] = nav[order - 1] if order.positive?
    expected_pagination["next"] = nav[order + 1] if order + 1 < nav.size
    pagination = document.css(".chapter-pagination a")
    errors << "#{route}: incorrect chapter pagination" unless pagination.size == expected_pagination.size &&
      pagination.to_h { |link| [link["rel"], link["href"]] } == expected_pagination
    errors << "#{route}: invalid Markdown download link" unless
      document.css("a[download]").map { |link| link["href"] } == ["#{baseurl}/#{lang}/guide.md"]

    search = document.at_css("#local-search")
    errors << "#{route}: search index points to a different locale" unless search["data-index"] == "#{baseurl}/#{lang}/search.json"

    expected_ids = item.fetch("toc").map { |entry| entry.fetch("id") }
    container = document.at_css("#guide-text, .chapter-index")
    headings = container.css("h1,h2,h3,h4,h5,h6").reject { |node| node["id"] == "chapter-index" }
    errors << "#{route}: headings or stable anchors lost" unless headings.map { |node| node["id"] } == expected_ids &&
      headings.count { |heading| heading.name == "h1" } == 1
    errors << "#{route}: incorrect table of contents anchors" unless
      document.css(".guide-toc a").map { |link| link["href"] } == expected_ids.drop(1).map { |id| "##{id}" }
    french = documents.fetch(route.sub(%r{^/[^/]+/}, "/fr/")).at_css("#guide-text, .chapter-index")
    errors << "#{route}: rendered code differs from French" unless rendered_code(container) == rendered_code(french)
    errors << "#{route}: rendered table structure differs from French" unless
      container.css("table").map { |table| table.css("tr").map { |row| row.css("th, td").size } } ==
      french.css("table").map { |table| table.css("tr").map { |row| row.css("th, td").size } }
    search_indexes[lang].concat(make_search_entries(document, lang, item))
  end
end

liquid_example = documents.fetch("/en/ch-15a/").css("pre code").map(&:text)
errors << "Liquid expressions were evaluated in the YAML example" unless liquid_example.any? do |code|
  code.include?('$' + '{{ github.sha }}')
end

sitemap = Nokogiri::XML(root.join("sitemap.xml").read) { |options| options.strict.nonet }
namespaces = { "sm" => "http://www.sitemaps.org/schemas/sitemap/0.9", "xhtml" => "http://www.w3.org/1999/xhtml" }
sitemap_urls = sitemap.xpath("/sm:urlset/sm:url", namespaces)
actual_sitemap = sitemap_urls.to_h do |node|
  location = node.at_xpath("sm:loc", namespaces).text
  links = node.xpath("xhtml:link", namespaces)
  errors << "#{location}: invalid sitemap alternate links" unless links.all? { |link| link["rel"] == "alternate" } &&
    links.size == links.map { |link| link["hreflang"] }.uniq.size
  [location, links.to_h { |alt| [alt["hreflang"], alt["href"]] }]
end
errors << "Sitemap locale coverage differs from canonical pages" unless sitemap_urls.size == expected_sitemap.size &&
  expected_sitemap == actual_sitemap

robots = root.join("robots.txt")
if baseurl.empty?
  rules = robots.file? ? robots.read.lines.map(&:strip) : []
  errors << "Host-level robots.txt must allow crawling and point to the deployed sitemap" unless
    rules.include?("Sitemap: #{origin}/sitemap.xml") && rules.none? { |line| line.match?(%r{\Adisallow:\s*/\z}i) }
elsif robots.exist?
  errors << "robots.txt must only be published at the host root"
end

search_indexes.each do |lang, entries|
  errors << "#{lang}: search index contains a foreign locale" unless
    entries.all? { |entry| entry.fetch(:lang) == lang && entry.fetch(:url).start_with?("/#{lang}/") }
  root.join(lang, "search.json").write(JSON.generate(entries) + "\n")
end

# Verify local routes, files and fragments, including links produced from prose.
documents.each do |route, document|
  document.css("a[href], link[href], script[src], img[src]").each do |node|
    value = node["href"] || node["src"]
    next if value.empty? || value.start_with?("//") || value.match?(/\A(?:mailto|tel|data):/)

    begin
      url = URI.join(origin + baseurl + route, value)
    rescue URI::InvalidURIError
      errors << "#{route}: invalid URL #{value}"
      next
    end
    next unless "#{url.scheme}://#{url.host}#{url.port == url.default_port ? '' : ":#{url.port}"}" == origin

    if !baseurl.empty? && !url.path.start_with?("#{baseurl}/")
      errors << "#{route}: link escapes baseurl #{value}"
      next
    end
    target = URI::DEFAULT_PARSER.unescape(url.path.delete_prefix(baseurl))
    path = html_file(root, target)
    unless path.file?
      errors << "#{route}: broken link #{value}"
      next
    end
    next if url.fragment.nil? || url.fragment.empty?

    linked = documents[target]
    fragment = URI::DEFAULT_PARSER.unescape(url.fragment)
    errors << "#{route}: missing link fragment #{value}" unless linked && linked.css("[id]").any? { |node| node["id"] == fragment }
  end
end

abort errors.uniq.join("\n") unless errors.empty?

puts "#{expected_sitemap.size} indexable HTML pages · #{search_indexes.values.sum(&:size)} search sections · links, HTML, SEO and locale isolation verified"
