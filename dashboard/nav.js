// Shared top-right menu: Home · Dashboard · Insights | How it's built (+ developer docs on doc pages) + KO/EN toggle.
// Usage: TopNav.render(containerEl, "arch", "ko", lang => { ...switch language in-page... })
// If onLang is omitted, the toggle navigates to the same page in the other language.
(function () {
  // read once at load: some pages rewrite the URL (?lang=) before rendering the menu
  const EMBED = /[?&]embed=/.test(location.search);
  // g: main = report menu, doc = developer docs (shown only on doc pages), none = opened by direct link only
  const PAGES = [
    { k: "home", g: "main", ko: "홈", en: "Home", href: l => `index.html?lang=${l}` },
    { k: "dash", g: "main", ko: "대시보드", en: "Dashboard", href: l => (l === "ko" ? "dashboard.ko.html" : "dashboard.html") },
    { k: "comp", g: "main", ko: "인사이트", en: "Insights", href: l => `competition.html?lang=${l}` },
    { k: "how", g: "main", sep: true, ko: "만든 방법", en: "How it's built", href: l => `how.html?lang=${l}` },
    { k: "arch", g: "doc", ko: "아키텍처", en: "Architecture", href: l => `architecture.html?lang=${l}` },
    { k: "learn", g: "doc", ko: "기술 해설", en: "Tech explained", href: l => `learn.html?lang=${l}` },
    { k: "talk", g: "none", ko: "발표", en: "Talk", href: l => `talk.html?lang=${l}` },
    { k: "trip", g: "none", ko: "여행 앨범", en: "Travel album", href: l => `travel.html?lang=${l}` }
  ];
  const css = `
  .topnav { display:flex; align-items:center; gap:8px; font-family:inherit; flex-shrink:0; }
  .topnav .pill { display:flex; gap:2px; background:#fff; border:1px solid #E1E6E3; border-radius:8px; padding:3px; }
  .topnav a { display:flex; align-items:center; gap:4px; padding:6px 14px; border-radius:6px; font-size:13.5px; font-weight:700; color:#5B6866; text-decoration:none; white-space:nowrap; transition:background .12s, color .12s; }
  .topnav .pill i { width:1px; margin:5px 6px; background:#C9D3CF; }
  .topnav .doc { align-items:center; } .topnav .doc b { font-size:12px; color:#5B6866; padding:0 4px 0 10px; }
  .topnav a:hover { background:#F3F6F3; color:#1F2A2A; }
  .topnav a.on { background:#1F7A74; color:#fff; }
  .topnav .lg { flex-shrink:0; white-space:nowrap; display:flex; background:#fff; border:1px solid #E1E6E3; border-radius:10px; padding:3px; }
  .topnav .lg button { all:unset; cursor:pointer; padding:5px 9px; border-radius:7px; font-size:11.5px; font-weight:700; color:#8A9592; }
  .topnav .lg button.on { background:#F3F6F3; color:#1F2A2A; }
  @media (max-width:1180px) { header { flex-wrap:wrap; row-gap:10px; } .topnav { flex-shrink:1; flex-wrap:wrap; max-width:100%; } .topnav .pill { flex-wrap:wrap; } }`;
  function render(el, active, lang, onLang) {
    if (EMBED) { el.style.display = "none"; return; }
    if (!document.getElementById("topnav-css")) { const s = document.createElement("style"); s.id = "topnav-css"; s.textContent = css; document.head.appendChild(s); }
    const cur = PAGES.find(p => p.k === active) || PAGES[0];
    const link = p => `${p.sep ? "<i></i>" : ""}<a href="${p.href(lang)}" class="${p.k === active ? "on" : ""}"${p.k === active ? ' aria-current="page"' : ""}>${p[lang]}</a>`;
    const group = g => PAGES.filter(p => p.g === g).map(link).join("");
    const extra = cur.g === "doc" ? `<div class="pill doc"><b>${lang === "ko" ? "개발 문서" : "Developer docs"}</b>${group("doc")}</div>` : "";
    el.innerHTML = `<nav class="topnav" aria-label="${lang === "ko" ? "페이지 이동" : "Pages"}"><div class="pill">${group("main")}</div>${extra}
      <div class="lg"><button data-l="ko" class="${lang === "ko" ? "on" : ""}">한국어</button><button data-l="en" class="${lang === "en" ? "on" : ""}">English</button></div></nav>`;
    el.querySelectorAll(".lg button").forEach(b => b.onclick = () => {
      const l = b.dataset.l; if (l === lang) return;
      if (onLang) { onLang(l); render(el, active, l, onLang); }
      else location.href = PAGES.find(p => p.k === active).href(l);
    });
  }
  window.TopNav = { render };
})();

// 💰 Money highlighter: wraps every amount ($10, ₩150k, 15만 원, 819원 …) in the mustard sub colour (.money) on every page.
// Runs again whenever a page re-renders (e.g. language switch). Skips SVG, scripts, inputs and elements marked .nomoney.
(function () {
  const st = document.createElement("style");
  st.textContent = `.money { display:inline-block; font-weight:800; color:#8A6400; font-variant-numeric:tabular-nums; white-space:nowrap; }`;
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
