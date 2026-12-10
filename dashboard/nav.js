// Shared top-right navigation widget: Home · Dashboard · Architecture · Roadmap + KO/EN toggle.
// Usage: TopNav.render(containerEl, "arch", "ko", lang => { ...switch language in-page... })
// If onLang is omitted, the toggle navigates to the same page in the other language.
(function () {
  const PAGES = [
    { k: "home", i: "🏠", ko: "홈",       en: "Home",         href: l => `index.html?lang=${l}` },
    { k: "dash", i: "📊", ko: "대시보드", en: "Dashboard",    href: l => (l === "ko" ? "dashboard.ko.html" : "dashboard.html") },
    { k: "arch", i: "🏗️", ko: "아키텍처", en: "Architecture", href: l => `architecture.html?lang=${l}` },
    { k: "road", i: "🚀", ko: "로드맵",   en: "Roadmap",      href: l => `roadmap.html?lang=${l}` }
  ];
  const css = `
  .topnav { display:flex; align-items:center; gap:8px; font-family:inherit; }
  .topnav .pill { display:flex; gap:2px; background:#fff; border:1px solid #E1E6E3; border-radius:12px; padding:3px; box-shadow:0 2px 8px rgba(31,42,42,.06); }
  .topnav a { display:flex; align-items:center; gap:5px; padding:6px 11px; border-radius:9px; font-size:12.5px; font-weight:700; color:#5B6866; text-decoration:none; white-space:nowrap; transition:background .12s, color .12s; }
  .topnav a:hover { background:#F3F6F3; color:#1F2A2A; }
  .topnav a.on { background:#1F7A74; color:#fff; }
  .topnav .lg { display:flex; background:#fff; border:1px solid #E1E6E3; border-radius:10px; padding:3px; }
  .topnav .lg button { all:unset; cursor:pointer; padding:5px 9px; border-radius:7px; font-size:11.5px; font-weight:700; color:#8A9592; }
  .topnav .lg button.on { background:#F3F6F3; color:#1F2A2A; }`;
  function render(el, active, lang, onLang) {
    if (!document.getElementById("topnav-css")) { const s = document.createElement("style"); s.id = "topnav-css"; s.textContent = css; document.head.appendChild(s); }
    el.innerHTML = `<nav class="topnav" aria-label="${lang === "ko" ? "페이지 이동" : "Pages"}"><div class="pill">${PAGES.map(p =>
      `<a href="${p.href(lang)}" class="${p.k === active ? "on" : ""}"${p.k === active ? ' aria-current="page"' : ""}><span>${p.i}</span>${p[lang]}</a>`).join("")}</div>
      <div class="lg"><button data-l="ko" class="${lang === "ko" ? "on" : ""}">한국어</button><button data-l="en" class="${lang === "en" ? "on" : ""}">English</button></div></nav>`;
    el.querySelectorAll(".lg button").forEach(b => b.onclick = () => {
      const l = b.dataset.l; if (l === lang) return;
      if (onLang) { onLang(l); render(el, active, l, onLang); }
      else location.href = PAGES.find(p => p.k === active).href(l);
    });
  }
  window.TopNav = { render };
})();
