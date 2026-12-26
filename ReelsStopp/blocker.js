// Körs i webbvyn på Instagram och YouTube. Appen räknar tiden och svarar om den är slut.
(function () {
  const OVERLAY_ID = "reels-stopp-overlay";
  const SITES = [
    {
      host: /(^|\.)youtube\.com$/,
      short: /^\/shorts(\/|$)/,
      name: "Shorts",
      hide: [
        "ytm-reel-shelf-renderer",
        "ytm-shorts-lockup-view-model",
        'grid-shelf-view-model:has(a[href^="/shorts"])',
        'ytm-rich-section-renderer:has(a[href^="/shorts"])',
        "ytm-pivot-bar-item-renderer:has(.pivot-shorts)",
        'a[href^="/shorts"]',
      ],
    },
    {
      host: /(^|\.)instagram\.com$/,
      short: /^\/([^/]+\/)?reels?(\/|$)/,
      name: "Reels",
      hide: [
        'article:has(a[href*="/reel/"])',
        'a[href^="/reels/"]',
        'a[href*="/reel/"]',
        'a[href$="/reels/"]',
      ],
    },
  ];

  const site = SITES.find((s) => s.host.test(location.hostname));
  if (!site) return;

  let lastTick = Date.now();
  let busy = false;

  function addStyle() {
    if (document.getElementById("reels-stopp-style") || !document.documentElement) return;
    const style = document.createElement("style");
    style.id = "reels-stopp-style";
    style.textContent = `
      html.reels-stopp-blocked :is(${site.hide.join(",")}) { display: none !important; }
      #${OVERLAY_ID} {
        position: fixed; inset: 0; z-index: 2147483647;
        display: flex; flex-direction: column; align-items: center; justify-content: center;
        gap: 16px; padding: 24px; background: #14213d; color: #fff;
        font: 18px/1.4 -apple-system, system-ui, sans-serif; text-align: center;
      }
      #${OVERLAY_ID} a {
        padding: 12px 20px; border-radius: 10px; background: #fff; color: #14213d;
        font-weight: 600; text-decoration: none;
      }`;
    document.documentElement.append(style);
  }

  function showOverlay() {
    if (document.getElementById(OVERLAY_ID) || !document.body) return;
    const overlay = document.createElement("div");
    overlay.id = OVERLAY_ID;
    const text = document.createElement("div");
    text.textContent = `Din tid för ${site.name} är slut för idag.`;
    const link = document.createElement("a");
    link.href = "/";
    link.textContent = "Till startsidan";
    overlay.append(text, link);
    document.body.append(overlay);
  }

  function render(blocked) {
    addStyle();
    document.documentElement.classList.toggle("reels-stopp-blocked", blocked);
    if (blocked && site.short.test(location.pathname)) {
      showOverlay();
      document.querySelectorAll("video").forEach((video) => video.pause());
    } else {
      document.getElementById(OVERLAY_ID)?.remove();
    }
  }

  // Sajterna byter sida utan omladdning, därför kontrolleras adressen varje sekund.
  async function tick() {
    if (busy) return;
    busy = true;
    try {
      const now = Date.now();
      const elapsed = (now - lastTick) / 1000;
      lastTick = now;
      const watching = document.visibilityState === "visible" && site.short.test(location.pathname);
      render(await window.webkit.messageHandlers.reelsStopp.postMessage({ watching, elapsed }));
    } finally {
      busy = false;
    }
  }

  tick();
  setInterval(tick, 1000);
})();
