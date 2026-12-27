// glossaire.js — bulles d'aide sur les termes et les symboles de textes/0-glossaire.md, dans les textes, les panneaux de calcul et les schémas.
const boite = document.getElementById("glossaire");
if (boite) {
  const G = JSON.parse(boite.textContent), def = new Map(), echappe = s => s.replace(/[.*+?^${}()|[\]\\]/g, "\\$&"), HORS = "svg,input,textarea,select,button,a,h1,h2,nav,header,footer,script,style,.terme,.bulle,.avis-lecteur";
  for (const [k, v] of Object.entries(G.termes)) for (const f of k.split("|")) def.set(f.trim().toLowerCase().replaceAll("’", "'"), v);
  const grec = Object.keys(G.symboles).filter(k => /^[Α-ω]$/.test(k)), formes = [...def.keys()].sort((a, b) => b.length - a.length).map(f => echappe(f).replaceAll("'", "['’]").replaceAll(" ", "\\s"));
  const motif = new RegExp(`(?<![\\p{L}\\p{N}])(?:(${formes.join("|")})s?|(${grec.join("|")}))(?![\\p{L}\\p{N}])`, "giu");
  const cle = s => { const k = s.toLowerCase().replaceAll("’", "'").replace(/\s/g, " "); return def.get(k) ?? def.get(k.replace(/s$/, "")); }, sens = m => m[1] ? (/^(elu|els|dcp)/i.test(m[1]) && m[1] !== m[1].toUpperCase() ? null : cle(m[0])) : G.symboles[m[2]];
  const terme = d => { const s = document.createElement("span"); s.className = "terme"; s.dataset.def = d; return s; };
  // Dans les explications, un terme n'est marqué qu'une fois par chapitre ou par question, et se lit aussi au clavier
  function marquer(racine) {
    const article = racine.closest(".comprendre"), vus = new Map(), chapitre = n => { const d = n.closest("details"); if (d) return d; let e = n; while (e.parentElement && e.parentElement.tagName !== "ARTICLE") e = e.parentElement; while (e && e.tagName !== "H2") e = e.previousElementSibling; return e || article; };
    const neuf = (n, d) => { if (!article) return true; const c = chapitre(n), s = vus.get(c) || vus.set(c, new Set()).get(c); if (s.has(d)) return false; s.add(d); return true; };
    for (const sub of racine.querySelectorAll("sub")) {                       // symbole à indice : la lettre qui précède, puis l'indice
      if (sub.closest(HORS)) continue; const t = sub.previousSibling, m = t?.nodeType === 3 && t.data.match(/(\p{L})$/u), d = m && G.symboles[`${m[1]}_${sub.textContent.trim()}`]; if (!d || !neuf(sub.parentElement, d)) continue;
      t.data = t.data.slice(0, -1); const s = terme(d); sub.before(s); s.append(m[1], sub); if (article) s.tabIndex = 0;
    }
    const w = document.createTreeWalker(racine, NodeFilter.SHOW_TEXT, n => n.data.trim().length < 1 || n.parentElement.closest(HORS + ",sub") ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT), noeuds = []; while (w.nextNode()) noeuds.push(w.currentNode);
    for (const n of noeuds) {
      if (n.nextSibling?.nodeName === "SUB" && /\p{L}$/u.test(n.data) && grec.includes(n.data.at(-1))) continue;
      const l = [...n.data.matchAll(motif)].map(m => [m, sens(m)]).filter(([, d]) => d && neuf(n.parentElement, d)); if (!l.length) continue;
      const f = document.createDocumentFragment(); let i = 0; for (const [m, d] of l) { f.append(n.data.slice(i, m.index)); const s = terme(d); s.textContent = m[0]; if (article) s.tabIndex = 0; f.append(s); i = m.index + m[0].length; } f.append(n.data.slice(i)); n.replaceWith(f);
    }
  }
  // La bulle
  const bulle = Object.assign(document.createElement("div"), { className: "bulle", id: "bulle", hidden: true }); bulle.setAttribute("role", "tooltip"); document.body.append(bulle); let cible = null, attente;
  const cacher = () => { clearTimeout(attente); bulle.hidden = true; cible?.removeAttribute?.("aria-describedby"); cible = null; };
  const montrer = (e, d) => {
    cacher(); cible = e; bulle.textContent = d; bulle.hidden = false; e.setAttribute("aria-describedby", "bulle");
    const r = e.getClientRects()[0] || e.getBoundingClientRect(), b = bulle.getBoundingClientRect(), x = Math.min(Math.max(8, r.left + r.width / 2 - b.width / 2), document.documentElement.clientWidth - b.width - 8), dessus = r.top - b.height - 8; bulle.style.left = x + "px"; bulle.style.top = (dessus > 90 ? dessus : r.bottom + 8) + "px";
  };
  const duSchema = e => { const s = e.textContent, m = s.match(new RegExp(motif.source, "iu")), d = m && sens(m); if (d) return d; const k = Object.keys(G.symboles).find(k => k.includes("_") && new RegExp(`(?<![\\p{L}\\p{N}])${echappe(k.replace("_", ""))}(?![\\p{L}\\p{N}])`, "u").test(s)); return k && G.symboles[k]; };
  const quoi = e => { const t = e.closest?.(".terme"); if (t) return [t, t.dataset.def]; const s = e.closest?.("svg text"); return s ? [s, duSchema(s)] : [null]; };
  document.addEventListener("pointerover", ev => { if (ev.pointerType === "touch") return; const [e, d] = quoi(ev.target); if (e === cible && e) return; cacher(); if (d) attente = setTimeout(() => montrer(e, d), 150); });
  document.addEventListener("click", ev => { const [e, d] = quoi(ev.target); d ? montrer(e, d) : cacher(); });
  document.addEventListener("focusin", ev => { const [e, d] = quoi(ev.target); d ? montrer(e, d) : cacher(); }); document.addEventListener("keydown", ev => { if (ev.key === "Escape") cacher(); }); addEventListener("scroll", cacher, true);
  // Le panneau de calcul est redessiné à chaque saisie : marquer ce qui vient d'être écrit
  const zones = () => document.querySelectorAll(".outil, .comprendre > article"), oeil = new MutationObserver(l => { const c = new Set(l.map(m => m.target).filter(t => t.isConnected && t.nodeType === 1 && !t.closest(".comprendre"))); suivre(() => c.forEach(marquer)); if (cible && !cible.isConnected) cacher(); });
  const suivre = f => { oeil.disconnect(); f(); for (const z of document.querySelectorAll(".outil")) oeil.observe(z, { childList: true, subtree: true }); };
  suivre(() => zones().forEach(marquer));
}
