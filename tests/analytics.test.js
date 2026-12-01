const assert = require("node:assert/strict");
const fs = require("node:fs");
const test = require("node:test");
const vm = require("node:vm");

const source = fs.readFileSync("site/assets/js/analytics.js", "utf8");
const origin = "https://notflorian.github.io";
const path = "/scala-agentic-engineering/";
const storageKey = "analytics-consent:" + path;
const measurement = "G-RSWG8SZLRK";

function run({ hostname = origin, stored, cookies = "" } = {}) {
  const elements = new Map(
    ["consent", "settings", "accept", "reject"].map((id) => [id, {
      hidden: true,
      focus() {},
      setAttribute() {},
      addEventListener(event, callback) { this[event] = callback; }
    }])
  );
  const panel = elements.get("consent");
  panel.dataset = { origin, path, container: "GTM-T9VJVR9S", measurement };
  const writes = new Map();
  const scripts = [];
  const deletedCookies = [];
  const document = {
    getElementById: (id) => elements.get(id.replace("analytics-", "")),
    createElement: () => ({}),
    addEventListener() {},
    head: { append: (script) => scripts.push(script) },
    get cookie() { return cookies; },
    set cookie(value) { deletedCookies.push(value); }
  };
  const window = { addEventListener(event, callback) { this[event] = callback; } };
  vm.runInNewContext(source, {
    document, window, location: { origin: hostname, hostname: new URL(hostname).hostname },
    localStorage: {
      getItem: (key) => key === storageKey ? stored : undefined,
      setItem: (key, value) => writes.set(key, JSON.parse(value))
    }
  });
  return { elements, panel, window, writes, scripts, deletedCookies };
}

test("does not load Google before consent or on preview origins", () => {
  const page = run();
  assert.equal(page.panel.hidden, false);
  assert.equal(page.scripts.length, 0);
  assert.equal(page.window.dataLayer, undefined);
  const preview = run({ hostname: "http://localhost:8000" });
  assert.equal(preview.panel.hidden, true);
  assert.equal(preview.scripts.length, 0);
});

test("rejects without loading the tag and remembers the choice", () => {
  const page = run();
  page.elements.get("reject").click();
  assert.equal(page.scripts.length, 0);
  assert.equal(page.writes.get(storageKey).choice, "rejected");
  assert.equal(page.panel.hidden, true);
});

test("loads the requested tag once, with analytics consent only", () => {
  const page = run();
  page.elements.get("accept").click();
  page.elements.get("accept").click();
  assert.deepEqual(page.scripts.map((script) => script.src), [
    "https://www.googletagmanager.com/gtm.js?id=GTM-T9VJVR9S"
  ]);
  assert.equal(page.window.dataLayer[0][2].ad_storage, "denied");
  assert.equal(page.window.dataLayer[0][2].ad_user_data, "denied");
  assert.equal(page.window.dataLayer[0][2].ad_personalization, "denied");
  assert.equal(page.window.dataLayer[1][2].analytics_storage, "granted");
  assert.equal(page.writes.get(storageKey).choice, "accepted");
});

test("restores valid consent and lets visitors withdraw", () => {
  const page = run({
    stored: JSON.stringify({ choice: "accepted", expires: Date.now() + 1000 }),
    cookies: "_ga=123; _ga_RSWG8SZLRK=456; scala_docs=789"
  });
  assert.equal(page.panel.hidden, true);
  assert.equal(page.scripts.length, 1);
  page.elements.get("settings").click();
  assert.equal(page.panel.hidden, false);
  page.elements.get("reject").click();
  assert.equal(page.window["ga-disable-" + measurement], true);
  assert.deepEqual(page.deletedCookies, [
    "_ga=; Max-Age=0; Path=/",
    "_ga=; Max-Age=0; Path=/; Domain=notflorian.github.io",
    "_ga_RSWG8SZLRK=; Max-Age=0; Path=/",
    "_ga_RSWG8SZLRK=; Max-Age=0; Path=/; Domain=notflorian.github.io"
  ].map((cookie) => cookie + "; Secure; SameSite=Lax"));
  const expired = run({ stored: JSON.stringify({ choice: "accepted", expires: Date.now() - 1 }) });
  assert.equal(expired.panel.hidden, false);
  assert.equal(expired.scripts.length, 0);
});

test("withdraws consent on other open guide tabs", () => {
  const page = run({
    stored: JSON.stringify({ choice: "accepted", expires: Date.now() + 1000 })
  });
  assert.equal(page.window["ga-disable-" + measurement], false);
  page.window.storage({
    key: storageKey,
    newValue: JSON.stringify({ choice: "rejected", expires: Date.now() + 1000 })
  });
  assert.equal(page.window["ga-disable-" + measurement], true);
  assert.equal(page.scripts.length, 1);
  assert.equal(page.panel.hidden, true);
});
