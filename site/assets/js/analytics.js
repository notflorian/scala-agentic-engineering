(() => {
  const panel = document.getElementById("analytics-consent");
  const { origin, path, container, measurement } = panel.dataset;
  if (location.origin !== origin) return;

  const settings = document.getElementById("analytics-settings");
  const accept = document.getElementById("analytics-accept");
  const reject = document.getElementById("analytics-reject");
  const cookiePrefix = "scala_docs";
  const storageKey = "analytics-consent:" + path;
  const maxAge = 180 * 24 * 60 * 60;
  const disable = "ga-disable-" + measurement;
  let loaded = false;
  let preference;
  try {
    preference = readPreference(localStorage.getItem(storageKey));
  } catch {
    // A blocked preference store leaves the visitor's choice on this page.
  }

  function readPreference(value) {
    try {
      return JSON.parse(value);
    } catch {
      return null;
    }
  }

  function showPreferences(show) {
    panel.hidden = !show;
    settings.setAttribute("aria-expanded", String(show));
  }

  function startAnalytics() {
    if (loaded) {
      window.gtag("consent", "update", { analytics_storage: "granted" });
      return;
    }
    loaded = true;
    window[disable] = false;
    window.dataLayer = window.dataLayer || [];
    window.gtag = function () { window.dataLayer.push(arguments); };
    window.gtag("consent", "default", {
      analytics_storage: "denied",
      ad_storage: "denied",
      ad_user_data: "denied",
      ad_personalization: "denied"
    });
    window.gtag("consent", "update", { analytics_storage: "granted" });
    window.gtag("set", {
      cookie_prefix: cookiePrefix,
      cookie_path: path,
      cookie_domain: "none",
      cookie_expires: maxAge,
      cookie_update: false,
      allow_google_signals: false,
      allow_ad_personalization_signals: false
    });
    window.gtag("js", new Date());
    window.dataLayer.push({ "gtm.start": Date.now(), event: "gtm.js" });

    const script = document.createElement("script");
    script.async = true;
    script.src = "https://www.googletagmanager.com/gtm.js?id=" + encodeURIComponent(container);
    document.head.append(script);
  }

  function stopAnalytics() {
    window[disable] = true;
    if (loaded) window.gtag("consent", "update", { analytics_storage: "denied" });
    for (const cookie of document.cookie.split(";")) {
      const name = cookie.trim().split("=")[0];
      if (name === cookiePrefix + "_ga" || name.startsWith(cookiePrefix + "_ga_")) {
        document.cookie = name + "=; Max-Age=0; Path=" + path + "; Secure; SameSite=Lax";
      }
    }
  }

  function applyPreference() {
    const choice = preference?.expires > Date.now() && preference.choice;
    if (choice === "accepted") {
      window[disable] = false;
      startAnalytics();
    } else {
      stopAnalytics();
    }
    showPreferences(choice !== "accepted" && choice !== "rejected");
  }

  function choose(choice) {
    preference = { choice, expires: Date.now() + maxAge * 1000 };
    try {
      localStorage.setItem(storageKey, JSON.stringify(preference));
    } catch {
      // The visitor's decision still applies to this page.
    }
    applyPreference();
    settings.focus();
  }

  applyPreference();
  window.addEventListener("storage", (event) => {
    if (event.key !== storageKey && event.key !== null) return;
    preference = readPreference(event.newValue);
    applyPreference();
  });
  document.addEventListener("visibilitychange", () => {
    if (!document.hidden && preference?.expires <= Date.now()) applyPreference();
  });
  settings.hidden = false;
  settings.addEventListener("click", () => {
    const opening = panel.hidden;
    showPreferences(opening);
    if (opening) reject.focus();
  });
  accept.addEventListener("click", () => choose("accepted"));
  reject.addEventListener("click", () => choose("rejected"));
})();
