(() => {
  // Exact 6-blade shutter geometry from Block/BlockApp.swift
  function createShutterSVG(isOn) {
    const cx = 9;
    const cy = 9;
    const r = 8;
    const opening = isOn ? 1.6 : 4.2;
    const blades = 6;

    const corners = Array.from({ length: blades }, (_, i) => {
      const angle = (i * 2 * Math.PI) / blades + Math.PI / 2;
      return {
        x: cx + opening * Math.cos(angle),
        y: cy + opening * Math.sin(angle),
      };
    });

    const holePath =
      corners
        .map((p, i) => `${i === 0 ? "M" : "L"}${p.x.toFixed(2)} ${p.y.toFixed(2)}`)
        .join(" ") + " Z";

    const discPath = `M ${cx} ${cy - r} A ${r} ${r} 0 1 0 ${cx} ${cy + r} A ${r} ${r} 0 1 0 ${cx} ${cy - r} Z`;

    const seams = corners
      .map((a, i) => {
        const b = corners[(i + 1) % blades];
        const len = Math.hypot(b.x - a.x, b.y - a.y);
        const ex = a.x + ((b.x - a.x) / len) * 2 * r;
        const ey = a.y + ((b.y - a.y) / len) * 2 * r;
        return `M${a.x.toFixed(2)} ${a.y.toFixed(2)} L${ex.toFixed(2)} ${ey.toFixed(2)}`;
      })
      .join(" ");

    const topColor = isOn ? "#65e07c" : "#ff756d";
    const bottomColor = isOn ? "#21ab37" : "#d92d23";
    const seamColor = isOn ? "#125c1e" : "#731712";

    return `
      <svg width="20" height="20" viewBox="0 0 18 18" aria-hidden="true">
        <defs>
          <linearGradient id="shutter-grad" x1="0" y1="0" x2="0" y2="1">
            <stop offset="0%" stop-color="${topColor}"/>
            <stop offset="100%" stop-color="${bottomColor}"/>
          </linearGradient>
          <clipPath id="shutter-clip">
            <circle cx="${cx}" cy="${cy}" r="${r}"/>
          </clipPath>
        </defs>
        <path d="${discPath} ${holePath}" fill="url(#shutter-grad)" fill-rule="evenodd"/>
        <path d="${seams}" stroke="${seamColor}" stroke-width="0.9" fill="none" clip-path="url(#shutter-clip)"/>
      </svg>
    `;
  }

  const BROWSER_GLYPHS = {
    safari: `<svg viewBox="0 0 24 24" fill="none" aria-hidden="true"><circle cx="12" cy="12" r="10" fill="#1d9bf0"/><circle cx="12" cy="12" r="8.2" stroke="#fff" stroke-opacity="0.35" stroke-width="1"/><path d="M15.8 8.2 13.4 13.4 8.2 15.8 10.6 10.6 15.8 8.2Z" fill="#fff"/><path d="M15.8 8.2 13.4 13.4 10.6 10.6 15.8 8.2Z" fill="#ff3b30"/></svg>`,
    chrome: `<svg viewBox="0 0 24 24" fill="none" aria-hidden="true"><circle cx="12" cy="12" r="10" fill="#34a853"/><path d="M12 2a10 10 0 0 1 8.66 5H12a5 5 0 0 0-4.33 2.5L4.6 4.2A9.96 9.96 0 0 1 12 2Z" fill="#ea4335"/><path d="M20.66 7A10 10 0 0 1 12 22l4.33-7.5A5 5 0 0 0 12 7h8.66Z" fill="#fbbc05"/><circle cx="12" cy="12" r="4.2" fill="#4285f4" stroke="#fff" stroke-width="1.3"/></svg>`,
    arc: `<svg viewBox="0 0 24 24" fill="none" aria-hidden="true"><circle cx="12" cy="12" r="10" fill="#5e5ce6"/><path d="M6.8 15.8c1-4.6 3.1-7.8 5.2-7.8s4.2 3.2 5.2 7.8" stroke="#fff" stroke-width="2.2" stroke-linecap="round"/><path d="M9.4 13.8h5.2" stroke="#fff" stroke-width="2" stroke-linecap="round"/></svg>`,
    brave: `<svg viewBox="0 0 24 24" fill="none" aria-hidden="true"><path d="M12 2.5 19.5 5.8 18 14.5 12 21.5 6 14.5 4.5 5.8 12 2.5Z" fill="#fb542b"/><path d="M12 6.8 15.5 9.2 14.4 14 12 16.4 9.6 14 8.5 9.2 12 6.8Z" fill="#fff"/></svg>`,
    edge: `<svg viewBox="0 0 24 24" fill="none" aria-hidden="true"><circle cx="12" cy="12" r="10" fill="#0078d4"/><path d="M19.5 14.5c-1.8 3.2-5.4 4.8-8.8 3.8-3.4-1-5.2-4.6-4.2-8 1-3.3 4.6-5.2 8-4.2 2.4.7 4 2.8 4.2 5.2H11.5c-.8 0-1.4.6-1.4 1.4 0 1.4 1.5 2.4 3.4 2.4 2.2 0 4.2-.8 6-.6Z" fill="#35c1f1"/></svg>`,
  };

  // Port of Block/Matcher.swift
  function normalizeSite(input) {
    let s = input.trim().toLowerCase();
    const schemeIdx = s.indexOf("://");
    if (schemeIdx !== -1) s = s.slice(schemeIdx + 3);
    const endIdx = s.search(/[/?#]/);
    if (endIdx !== -1) s = s.slice(0, endIdx);
    const atIdx = s.lastIndexOf("@");
    if (atIdx !== -1) s = s.slice(atIdx + 1);
    const colonIdx = s.indexOf(":");
    if (colonIdx !== -1) s = s.slice(0, colonIdx);
    if (s.startsWith("www.")) s = s.slice(4);
    while (s.endsWith(".")) s = s.slice(0, -1);
    if (!s.includes(".") || s.includes(" ") || s.startsWith(".")) return null;
    return s;
  }

  function matchBlockedSite(url, sites) {
    try {
      let host = new URL(url).hostname.toLowerCase();
      while (host.endsWith(".")) host = host.slice(0, -1);
      return sites.find((site) => host === site || host.endsWith("." + site)) || null;
    } catch {
      return null;
    }
  }

  const DEMO_BROWSERS = [
    { id: "safari", name: "Safari" },
    { id: "chrome", name: "Chrome" },
    { id: "arc", name: "Arc" },
    { id: "brave", name: "Brave" },
    { id: "edge", name: "Edge" },
  ];

  const state = {
    isOn: true,
    sites: ["youtube.com", "x.com"],
    selectedBrowsers: new Set(["safari", "arc"]),
    previewBrowser: "safari",
    activeTabUrl: "https://www.youtube.com/watch?v=dQw4w9WgXcQ",
    lastPreviewKey: "",
  };

  const els = {
    shutter: document.getElementById("demo-shutter"),
    shutterBtn: document.getElementById("hero-shutter-btn"),
    toggle: document.getElementById("demo-toggle"),
    siteForm: document.getElementById("demo-site-form"),
    siteInput: document.getElementById("demo-site-input"),
    siteList: document.getElementById("demo-site-list"),
    browserToggles: document.getElementById("demo-browser-toggles"),
    previewContent: document.getElementById("preview-content"),
    previewHeading: document.getElementById("preview-heading"),
    previewSub: document.getElementById("preview-sub"),
    previewPills: Array.from(document.querySelectorAll("[data-preview-browser]")),
    tabs: Array.from(document.querySelectorAll("[data-tab-url]")),
  };

  let swapTimer = null;

  function updatePreview(heading, sub, key) {
    if (key === state.lastPreviewKey) return;
    const isInitial = state.lastPreviewKey === "";
    state.lastPreviewKey = key;

    if (isInitial) {
      els.previewHeading.textContent = heading;
      els.previewSub.textContent = sub;
      return;
    }

    clearTimeout(swapTimer);
    els.previewContent.classList.add("is-swapping");
    swapTimer = setTimeout(() => {
      els.previewHeading.textContent = heading;
      els.previewSub.textContent = sub;
      els.previewContent.classList.remove("is-swapping");
    }, 90);
  }

  function render() {
    els.shutter.innerHTML = createShutterSVG(state.isOn);
    els.toggle.checked = state.isOn;

    const browserObj = DEMO_BROWSERS.find((b) => b.id === state.previewBrowser);
    els.previewPills.forEach((pill) => {
      const active = pill.getAttribute("data-preview-browser") === state.previewBrowser;
      pill.classList.toggle("is-active", active);
      pill.setAttribute("aria-selected", String(active));
    });

    els.siteList.innerHTML = "";
    state.sites.forEach((site) => {
      const li = document.createElement("li");
      li.className = "site-row";
      li.innerHTML = `
        <span class="site-row-name"></span>
        <button type="button" class="site-remove" aria-label="Remove ${site}">
          <svg width="13" height="13" viewBox="0 0 16 16" fill="currentColor" aria-hidden="true">
            <path d="M8 1.5a6.5 6.5 0 1 0 0 13 6.5 6.5 0 0 0 0-13Zm2.3 4.2a.65.65 0 0 1 0 .92L8.92 8l1.38 1.38a.65.65 0 1 1-.92.92L8 8.92l-1.38 1.38a.65.65 0 1 1-.92-.92L7.08 8 5.7 6.62a.65.65 0 0 1 .92-.92L8 7.08l1.38-1.38a.65.65 0 0 1 .92 0Z"/>
          </svg>
        </button>
      `;
      li.querySelector(".site-row-name").textContent = site;
      li.querySelector(".site-remove").addEventListener("click", () => {
        state.sites = state.sites.filter((s) => s !== site);
        render();
      });
      els.siteList.appendChild(li);
    });

    els.browserToggles.innerHTML = "";
    DEMO_BROWSERS.forEach((browser) => {
      const selected = state.selectedBrowsers.has(browser.id);
      const btn = document.createElement("button");
      btn.type = "button";
      btn.className = "browser-toggle-btn";
      btn.setAttribute("aria-pressed", String(selected));
      btn.setAttribute("aria-label", browser.name);
      btn.title = browser.name;
      btn.innerHTML = BROWSER_GLYPHS[browser.id];
      btn.addEventListener("click", () => {
        if (state.selectedBrowsers.has(browser.id)) {
          state.selectedBrowsers.delete(browser.id);
        } else {
          state.selectedBrowsers.add(browser.id);
        }
        render();
      });
      els.browserToggles.appendChild(btn);
    });

    els.tabs.forEach((tab) => {
      const active = tab.getAttribute("data-tab-url") === state.activeTabUrl;
      tab.classList.toggle("is-active", active);
      tab.setAttribute("aria-selected", String(active));
    });

    const browserPicked = state.selectedBrowsers.has(state.previewBrowser);
    const matchedSite = matchBlockedSite(state.activeTabUrl, state.sites);
    const host = new URL(state.activeTabUrl).hostname.replace(/^www\./, "");

    if (state.isOn && browserPicked && matchedSite) {
      updatePreview(
        `${matchedSite} is blocked`,
        "Turn Block off from the menu bar to visit it.",
        `blocked:${matchedSite}`
      );
    } else if (!matchedSite) {
      updatePreview(host, "Not on your block list.", `unlisted:${host}`);
    } else if (!state.isOn) {
      updatePreview(host, "Blocking is off.", `off:${host}`);
    } else {
      updatePreview(
        host,
        `${browserObj.name} isn\u2019t selected in Block.`,
        `unpicked:${state.previewBrowser}:${host}`
      );
    }
  }

  els.toggle.addEventListener("change", () => {
    state.isOn = els.toggle.checked;
    render();
  });

  els.shutterBtn.addEventListener("click", () => {
    state.isOn = !state.isOn;
    render();
  });

  els.siteForm.addEventListener("submit", (e) => {
    e.preventDefault();
    const normalized = normalizeSite(els.siteInput.value);
    if (!normalized) {
      els.siteInput.classList.add("is-invalid");
      return;
    }
    els.siteInput.classList.remove("is-invalid");
    if (!state.sites.includes(normalized)) state.sites.push(normalized);
    els.siteInput.value = "";
    render();
  });

  els.siteInput.addEventListener("input", () => {
    els.siteInput.classList.remove("is-invalid");
  });

  els.previewPills.forEach((pill) => {
    pill.addEventListener("click", () => {
      state.previewBrowser = pill.getAttribute("data-preview-browser");
      render();
    });
  });

  els.tabs.forEach((tab) => {
    tab.addEventListener("click", () => {
      state.activeTabUrl = tab.getAttribute("data-tab-url");
      render();
    });
  });

  // Copy button with subtle blur crossfade
  document.querySelectorAll("[data-copy]").forEach((btn) => {
    let resetTimer = null;
    btn.addEventListener("click", async () => {
      try {
        await navigator.clipboard.writeText(btn.getAttribute("data-copy"));
      } catch {
        return;
      }
      const label = btn.querySelector(".copy-label");
      clearTimeout(resetTimer);
      label.classList.add("is-swapping");
      setTimeout(() => {
        label.textContent = "Copied";
        label.classList.remove("is-swapping");
      }, 90);
      resetTimer = setTimeout(() => {
        label.classList.add("is-swapping");
        setTimeout(() => {
          label.textContent = "Copy";
          label.classList.remove("is-swapping");
        }, 90);
      }, 1600);
    });
  });

  render();
})();
