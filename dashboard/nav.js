// Shared top-right navigation widget: Home · Talk · Dashboard · Architecture · Roadmap · Insights & competition · Retro · Travel album · Tech explained + KO/EN toggle.
// Usage: TopNav.render(containerEl, "arch", "ko", lang => { ...switch language in-page... })
// If onLang is omitted, the toggle navigates to the same page in the other language.
(function () {
  // read once at load: some pages rewrite the URL (?lang=) before rendering the menu
  const EMBED = /[?&]embed=/.test(location.search);
  const PAGES = [
    { k: "home", i: "🏠", ko: "홈",       en: "Home",         href: l => `index.html?lang=${l}` },
    { k: "talk", i: "🎤", ko: "발표", en: "Talk", href: l => `talk.html?lang=${l}` },
    { k: "dash", i: "📊", ko: "대시보드", en: "Dashboard",    href: l => (l === "ko" ? "dashboard.ko.html" : "dashboard.html") },
    { k: "arch", i: "🏗️", ko: "아키텍처", en: "Architecture", href: l => `architecture.html?lang=${l}` },
    { k: "road", i: "🚀", ko: "로드맵",   en: "Roadmap",      href: l => `roadmap.html?lang=${l}` },
    { k: "comp", i: "💡", ko: "인사이트·경쟁", en: "Insights", href: l => `competition.html?lang=${l}` },
    { k: "retro", i: "🪞", ko: "회고", en: "Retro", href: l => `retro.html?lang=${l}` },
    { k: "trip", i: "☁️", ko: "여행 앨범", en: "Travel album", href: l => `travel.html?lang=${l}` },
    { k: "learn", i: "📖", ko: "기술 해설", en: "Tech explained", href: l => `learn.html?lang=${l}` }
  ];
  const css = `
  .topnav { display:flex; align-items:center; gap:8px; font-family:inherit; flex-shrink:0; }
  .topnav .pill { display:flex; gap:2px; background:#fff; border:1px solid #E1E6E3; border-radius:12px; padding:3px; box-shadow:0 2px 8px rgba(31,42,42,.06); }
  .topnav a { display:flex; align-items:center; gap:4px; padding:6px 9px; border-radius:9px; font-size:12.2px; font-weight:700; color:#5B6866; text-decoration:none; white-space:nowrap; transition:background .12s, color .12s; }
  .topnav a:hover { background:#F3F6F3; color:#1F2A2A; }
  .topnav a.on { background:#1F7A74; color:#fff; }
  .topnav .lg { flex-shrink:0; white-space:nowrap; display:flex; background:#fff; border:1px solid #E1E6E3; border-radius:10px; padding:3px; }
  .topnav .lg button { all:unset; cursor:pointer; padding:5px 9px; border-radius:7px; font-size:11.5px; font-weight:700; color:#8A9592; }
  .topnav .lg button.on { background:#F3F6F3; color:#1F2A2A; }
  @media (max-width:1180px) { header { flex-wrap:wrap; row-gap:10px; } .topnav { flex-shrink:1; flex-wrap:wrap; max-width:100%; } .topnav .pill { flex-wrap:wrap; } }`;
  function render(el, active, lang, onLang) {
    if (EMBED) { el.style.display = "none"; return; }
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

// 💰 Money highlighter: wraps every amount ($10, ₩150k, 15만 원, 819원 …) in a yellow .money chip on every page.
// Runs again whenever a page re-renders (e.g. language switch). Skips SVG, scripts, inputs and elements marked .nomoney.
(function () {
  const st = document.createElement("style");
  st.textContent = `.money { display:inline-block; font-weight:800; color:#7A5200; background:#FFF3D1; border:1px solid #F1D48A; border-radius:7px; padding:0 6px; line-height:1.35; font-variant-numeric:tabular-nums; white-space:nowrap; }`;
  document.head.appendChild(st);
  const RE = /(?:[$₩]\d[\d.,]*(?:\s?[–~-]\s?[$₩]?\d[\d.,]*)?[kKM]?\+?)|(?:(?<![A-Za-z\d.,])\d[\d,.]*만?(?:\s?[–~]\s?\d[\d,.]*)?(?:\s?만\s?원|\s?천\s?원|\s?억\s?원|원|\s?KRW))/g;
  const HAS = new RegExp(RE.source);
  const SKIP = "script,style,svg,textarea,input,select,.money,.nomoney,code";
  function wrap(root) {
    const w = document.createTreeWalker(root, NodeFilter.SHOW_TEXT, { acceptNode: n => (!n.parentElement || n.parentElement.closest(SKIP) || !HAS.test(n.nodeValue)) ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT });
    const list = []; let n; while ((n = w.nextNode())) list.push(n);
    list.forEach(t => {
      const s = t.nodeValue, frag = document.createDocumentFragment(); let last = 0; RE.lastIndex = 0; let m;
      while ((m = RE.exec(s))) { frag.append(s.slice(last, m.index)); const sp = document.createElement("span"); sp.className = "money"; sp.textContent = m[0]; frag.append(sp); last = m.index + m[0].length; }
      frag.append(s.slice(last)); t.replaceWith(frag);
    });
    RE.lastIndex = 0;
  }
  let busy = false, timer = 0;
  const run = () => { if (busy) return; busy = true; wrap(document.body); busy = false; };
  document.addEventListener("DOMContentLoaded", () => {
    run();
    new MutationObserver(() => { if (busy) return; clearTimeout(timer); timer = setTimeout(run, 30); }).observe(document.body, { childList:true, subtree:true });
  });
})();
