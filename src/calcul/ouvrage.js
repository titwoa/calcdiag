// ouvrage.js — onglet « Ouvrage » : relevé (nom, fichier), valeurs communes à tous les onglets, carottes, bilan. Textes : textes/1-ouvrage.md.
import { carottes } from "./moteur-ouvrage.js";
import { proposer } from "./doutes.js";
import { fr, pct, classe, echappe, BARRE } from "./commun.js";
import { lire, ecrire, maj, vide, nettoyer, enMemoire, ORIGINES } from "./releve.js";
import { bilan, COULEUR } from "./onglet.js";
import donnees from "../donnees.json";

// [clé, unité, mini, maxi, genre de doute]
export const communs = {
  charges: [["q", "kN/m²", 0, 60, "charge"], ["psi2", "", 0, 1], ["Qk", "kN", 0, 50, "charge"], ["Q", "kN", 0, 500, "charge"], ["plat", "cm", 5, 100]],
  materiaux: [["fck", "MPa", 10, 50, "beton"], ["fyk", "MPa", 200, 500, "acier"]],
  sol: [["qadm", "kPa", 10, 2000, "portance"], ["pl", "MPa", .05, 10, "portance"], ["qd", "MPa", .1, 100, "portance"], ["rb", "", 1, 60, "portance"], ["EM", "MPa", .2, 300, "module"], ["al", "", .2, 1]],
};
export const USAGES = { A: [2, .3, 2], B: [3, .3, 4.5], C1: [3, .6, 4], C2: [4, .6, 4], C3: [5, .6, 4], C4: [5, .6, 7], C5: [5, .6, 4.5], D1: [4, .6, 4], D2: [5, .6, 7], E1: [7.5, .8, 7] };                 // EN 1991-1-1, tableaux 6.2 et 6.4 ; EN 1990, tableau A1.1
export const ACIERS = { lisse: [235], ha58: [380], ha66: [390], ha83: [400], ha95: [500], ha_inconnu: [400, 390, 400], tout_inconnu: [235] };                                   // guide 2, fiche des nuances
const lu = s => { const x = String(s).replace(/\s/g, "").replace(",", "."); return x === "" ? NaN : Number(x); }, dit = v => String(+v.toFixed(3)).replace(".", ",");
export function monter(racine, textes, faire, id, autres) {
  const $ = k => racine.querySelector(`[data-id="${k}"]`), un = s => racine.querySelector(s), tous = s => racine.querySelectorAll(s);
  const t = (cle, v = {}) => { const x = cle.split(".").reduce((o, k) => o?.[k], textes); if (x == null) throw new Error(`Texte absent des fichiers .md : ${cle}`); return String(x).replace(/\{(\w+)\}/g, (m, k) => k in v ? v[k] : m); };
  const plats = Object.values(communs).flat(), change = f => { maj(f); bilanTous(); marquer(); };
  const choisir = (k, l, titre) => `<label class="choix large"><span class="nom">${titre}</span><select data-${k}><option value="">${t("rien")}</option>${l.map(v => `<option value="${v}">${t(`${k}s.${v}`)}</option>`).join("")}</select></label>`;
  const commun = (cle, l) => `<label class="choix large"><span class="nom">${t(`listes.${cle}.titre`)}</span><select data-commun="${cle}"><option value="">${t("rien")}</option>${l.map(v => `<option value="${v}">${t(`listes.${cle}.v_${v}`)}</option>`).join("")}</select></label>`;
  const champ = ([k, u]) => `<div class="case" data-c="${k}"><label><span class="nom">${t("champs." + k)}</span><span class="champ"><input data-id="i_${k}" inputmode="decimal" placeholder="—">${u ? `<span>${u}</span>` : ""}</span></label><button type="button" class="plus" data-plus="${k}" aria-expanded="false" title="${t("doutes.bouton")}" aria-label="${t("doutes.bouton")} : ${t("champs." + k)}">±</button><div class="detail" data-detail="${k}" hidden><label>${t("doutes.bas")}<input data-borne="0" inputmode="decimal"></label><label>${t("doutes.haut")}<input data-borne="1" inputmode="decimal"></label><label class="large">${t("doutes.origine")}<select data-origine><option value="">${t("origines.aucune")}</option>${ORIGINES.map(x => `<option value="${x}">${t("origines." + x)}</option>`).join("")}</select></label></div><small class="etat" data-etat="${k}"></small></div>`;
  const avant = { charges: choisir("usage", Object.keys(USAGES), t("usage_titre")) + `<p class="alerte large">${t("aides.usage")}</p>`, materiaux: choisir("acier", Object.keys(ACIERS), t("acier_titre")) + commun("barre", BARRE), sol: commun("methode", ["pressio", "penetro", "etude"]) + commun("nature", ["argile", "sable", "craie", "marne"]) };
  $("saisie").innerHTML = `<fieldset><legend>${t("groupes.ouvrage")}</legend><div class="grille"><label class="large">${t("fiche.nom")}<span class="champ"><input data-fiche="nom" maxlength="120" class="libre"></span></label><label>${t("fiche.date")}<span class="champ"><input data-fiche="date" type="date" class="libre"></span></label><label>${t("fiche.auteur")}<span class="champ"><input data-fiche="auteur" maxlength="120" class="libre"></span></label></div></fieldset><p class="aide avant">${t("communs_aide")}</p>` + Object.entries(communs).map(([g, l]) => `<fieldset><legend>${t("groupes." + g)}</legend>${avant[g]}<div class="grille">${l.map(champ).join("")}</div>${textes.aides?.[g] ? `<p class="aide">${textes.aides[g]}</p>` : ""}</fieldset>`).join("");

  function marquer() {
    const r = lire(), actif = document.activeElement;
    for (const x of tous("[data-fiche]")) if (x !== actif) x.value = r.ouvrage[x.dataset.fiche] || ""; for (const x of tous("[data-commun]")) x.value = r.communs[x.dataset.commun] ?? "";
    for (const [k] of plats) { const c = un(`.case[data-c="${k}"]`), v = r.communs[k], d = r.doutes[k], o = r.origines[k]; if ($("i_" + k) !== actif) $("i_" + k).value = v === undefined ? "" : dit(v); c.classList.toggle("lie", v !== undefined); un(`[data-etat="${k}"]`).textContent = [d ? `${dit(d[0])} … ${dit(d[1])}` : "", o ? t("origines." + o).toLowerCase() : ""].filter(Boolean).join(" · "); c.querySelectorAll("[data-borne]").forEach((x, i) => { if (x !== actif) x.value = d ? dit(d[i]) : ""; }); c.querySelector("[data-origine]").value = o || ""; }
    $("memoire").textContent = enMemoire() ? t("memoire_refusee") : "";
  }
  let resultats = [];
  function bilanTous() {
    const r = lire(), nom = x => textes.elements[x], ids = Object.keys(textes.elements).filter(x => autres[x]), faits = ids.filter(x => r.onglets[x]), lignes = [];
    for (const x of faits) { let b; try { b = bilan(r, x, (o) => autres[x]({ ...o, autres })); } catch { b = null; } const p = b?.V ? b.pire : null, or = b ? Object.values(b.S.origines) : []; lignes.push({ x, p, f: b?.f, issue: b?.issue, mes: or.filter(o => o !== "suppose").length, sup: or.filter(o => o === "suppose").length, propres: b ? [...b.S.libres].filter(k => b.o.communs?.[k] && r.communs[b.o.communs[k]] !== undefined).length : 0 }); }
    const mot = l => l.f ? t("doutes.court_" + l.f.verdict) : l.p ? { nok: t("verdict.ligne_non"), ok: t("verdict.ligne_ok") }[l.issue] || t("etats." + l.issue) : "", pc = x => x === undefined ? "" : x.toFixed(2).replace(".", ",");
    resultats = lignes.map(l => [nom(l.x), pc(l.p?.taux), pc(l.f?.chef.bas), pc(l.f?.chef.haut), mot(l), l.mes, l.sup]);
    const lien = x => `<a href="${textes.liens[x]}">${nom(x)}</a>`, issue = l => l.f ? `<span class="puce ${COULEUR[l.f.verdict]}">${t("doutes.court_" + l.f.verdict)}</span>` : l.p ? `<span class="puce ${["hors", "nonv"].includes(l.issue) ? "juste" : classe(l.p.taux)}">${mot(l)}</span>` : "—";
    $("bilan").innerHTML = lignes.length ? `<table class="tableau"><tr><th>${t("bilan.element")}</th><th>${t("bilan.taux")}</th><th>${t("bilan.plage")}</th><th>${t("bilan.issue")}</th><th>${t("bilan.origines")}</th></tr>${lignes.map(l => `<tr><td>${lien(l.x)}</td><td class="nb">${l.p ? pct(l.p.taux) : "—"}</td><td class="nb">${l.f ? `${pct(l.f.chef.bas)} … ${pct(l.f.chef.haut)}` : "—"}</td><td>${issue(l)}</td><td>${t("bilan.compte", { m: l.mes, s: l.sup })}${l.propres ? ` ${t("bilan.propres", { n: l.propres })}` : ""}</td></tr>`).join("")}</table>` : `<p>${t("bilan.vide")}</p>`;
    const reste = ids.filter(x => !r.onglets[x]), pire = lignes.filter(l => l.p).sort((a, b) => b.p.taux - a.p.taux)[0];
    $("verdict").innerHTML = `<h2>${t("resume.titre")}</h2><div class="grand">${faits.length}<small> / ${ids.length}</small></div><div>${t("resume.remplis")}</div>${pire ? `<p class="fourche ${pire.p.taux > 1 ? "refus" : "passe"}"><strong>${t("resume.faible")}</strong><br>${lien(pire.x)} : ${pct(pire.p.taux)}</p>` : ""}${reste.length ? `<h3>${t("resume.reste")}</h3><ul class="liens">${reste.map(x => `<li>${lien(x)}</li>`).join("")}</ul>` : ""}<h3>${t("resume.communs")}</h3><p>${Object.keys(r.communs).length ? t("resume.nombre", { n: Object.keys(r.communs).length }) : t("resume.aucun")}</p><p class="aide">${t("verdict.mise_en_garde")}</p>`;
  }
  // ---- Carottes
  function dessinCarottes() {
    const l = lire().carottes, K = carottes(l, donnees.kn);
    $("carottes").innerHTML = `<table class="tableau saisie-table"><tr><th></th><th>${t("carottes.f")}</th><th>${t("carottes.D")}</th><th>${t("carottes.l")}</th><th>${t("carottes.fis")}</th><th></th></tr>${[...l, {}].map((c, i) => `<tr data-ligne="${i}"><td>${i < l.length ? i + 1 : "+"}</td>${["f", "D", "l"].map(k => `<td><input inputmode="decimal" data-k="${k}" value="${c[k] !== undefined ? dit(c[k]) : k === "D" ? "80" : ""}" aria-label="${t("carottes." + k)}"></td>`).join("")}<td class="nb">${i < l.length ? K.s[i].bon ? fr(K.s[i].fis, 1) : t("carottes.non") : ""}</td><td>${i < l.length ? `<button type="button" data-oter="${i}" aria-label="${t("carottes.oter")}">×</button>` : ""}</td></tr>`).join("")}</table>` + (K.fck ? `<div class="conclusion"><p>${t("carottes.resultat", { n: K.n, m: fr(K.m, 1), s: fr(K.sig, 1), k: fr(K.kn), is: fr(K.fis, 1), f: fr(K.fck, 1) })}</p>${K.norme ? "" : `<p class="alerte">${t("carottes.hors_norme", { n: K.minimum })}</p>`}${K.dispersion > .15 ? `<p class="alerte">${t("carottes.dispersion", { v: fr(100 * K.dispersion, 0) })}</p>` : ""}<button type="button" data-id="utiliser">${t("carottes.utiliser", { f: fr(Math.floor(Math.min(50, K.fck)), 0) })}</button></div>` : `<p class="aide">${t("carottes.trois")}</p>`);
    for (const tr of tous("[data-ligne]")) tr.addEventListener("change", () => { const i = +tr.dataset.ligne, v = Object.fromEntries([...tr.querySelectorAll("[data-k]")].map(x => [x.dataset.k, lu(x.value)])), bon = v.f > 0 && v.f < 150 && v.D >= 30 && v.D <= 200 && v.l > 0 && v.l < 1000; tr.classList.toggle("faux", !bon); if (!bon) return; maj(r => { r.carottes[i] = v; }); dessinCarottes(); });
    for (const b of tous("[data-oter]")) b.onclick = () => { maj(r => { r.carottes.splice(+b.dataset.oter, 1); }); dessinCarottes(); };
    if ($("utiliser")) $("utiliser").onclick = () => change(r => { const f = Math.max(10, Math.floor(Math.min(50, K.fck))); r.communs.fck = f; r.origines.fck = "mesure"; r.doutes.fck = proposer("beton", f, 10, 50); });
  }
  // ---- Saisie
  for (const x of tous("[data-fiche]")) x.addEventListener("input", () => maj(r => { r.ouvrage[x.dataset.fiche] = x.value; }));
  for (const x of tous("[data-commun]")) x.addEventListener("change", () => change(r => { x.value ? r.communs[x.dataset.commun] = x.value : delete r.communs[x.dataset.commun]; }));
  un("[data-usage]").addEventListener("change", ev => { const u = USAGES[ev.target.value]; if (u) change(r => { [r.communs.q, r.communs.psi2, r.communs.Qk] = u; for (const k of ["q", "Qk"]) { delete r.doutes[k]; r.origines[k] = "suppose"; } }); });
  un("[data-acier]").addEventListener("change", ev => { const a = ACIERS[ev.target.value]; if (a) change(r => { r.communs.fyk = a[0]; r.origines.fyk = "suppose"; r.communs.barre = { lisse: "lisse", tout_inconnu: "inconnue" }[ev.target.value] || "relief"; a[1] ? r.doutes.fyk = [a[1], a[2]] : delete r.doutes.fyk; }); });
  for (const [k, , min, max] of plats) {
    const c = un(`.case[data-c="${k}"]`), b = [...c.querySelectorAll("[data-borne]")], d = c.querySelector(".detail"), p = c.querySelector(".plus");
    $("i_" + k).addEventListener("input", ev => { const vide = !ev.target.value.trim(), v = lu(ev.target.value), bon = vide || v >= min && v <= max; ev.target.parentNode.classList.toggle("faux", !bon); ev.target.title = bon ? "" : `${dit(min)} … ${dit(max)}`; if (bon) change(r => { if (vide) for (const z of ["communs", "doutes", "origines"]) delete r[z][k]; else { r.communs[k] = v; const q = r.doutes[k]; if (q && (v < q[0] || v > q[1])) delete r.doutes[k]; } }); });
    p.onclick = () => { d.hidden = !d.hidden; p.setAttribute("aria-expanded", !d.hidden); c.classList.toggle("ouvert", !d.hidden); };
    b.forEach(x => x.addEventListener("input", () => { const v = b.map(y => lu(y.value)), vides = b.every(y => !y.value.trim()), bon = vides || v.every(y => y >= min && y <= max) && v[0] <= v[1]; b.forEach(y => y.classList.toggle("faux", !bon)); if (bon) change(r => { vides ? delete r.doutes[k] : r.doutes[k] = v; }); }));
    c.querySelector("[data-origine]").addEventListener("change", ev => change(r => { ev.target.value ? r.origines[k] = ev.target.value : delete r.origines[k]; }));
  }
  $("saisie").onsubmit = ev => ev.preventDefault();
  const tout = () => { marquer(); bilanTous(); dessinCarottes(); }, dire = s => { $("message").textContent = s; };
  const ecrireFichier = (texte, type, prefixe, ext) => { const n = (lire().ouvrage.nom || "ouvrage").normalize("NFD").replace(/[\u0300-\u036f]/g, "").replace(/[^A-Za-z0-9]+/g, "-").replace(/^-|-$/g, "").slice(0, 40) || "ouvrage", url = URL.createObjectURL(new Blob([texte], { type })), a = Object.assign(document.createElement("a"), { href: url, download: `${prefixe}-${n}-${new Date().toISOString().slice(0, 10)}.${ext}` }); document.body.append(a); a.click(); a.remove(); setTimeout(() => URL.revokeObjectURL(url), 60000); };
  $("enregistrer").onclick = () => { ecrireFichier(JSON.stringify(lire(), null, 1), "application/json", "releve", "json"); dire(t("fichier.enregistre")); };
  // Tableau des résultats : point-virgule et virgule décimale, comme l'attend un tableur réglé en français ; l'apostrophe devant = + - @ empêche qu'un nom soit lu comme une formule
  $("tableur").onclick = () => { if (!resultats.length) return dire(t("fichier.tableur_vide")); const c = x => `"${String(x).replace(/^[=+\-@]/, "'$&").replace(/"/g, '""')}"`; ecrireFichier("\ufeff" + [textes.fichier.tableur_colonnes, ...resultats].map(l => l.map(c).join(";")).join("\r\n") + "\r\n", "text/csv;charset=utf-8", "resultats", "csv"); dire(t("fichier.tableur_ecrit")); };
  $("ouvrir").onclick = () => $("fichier").click();
  $("fichier").onchange = async ev => { const f = ev.target.files[0]; ev.target.value = ""; if (!f) return; let r = null; try { if (f.size < 2e6) r = nettoyer(JSON.parse(await f.text())); } catch { /* fichier illisible : r reste vide */ } if (!r) return dire(t("fichier.refuse")); const a = lire(); if ((Object.keys(a.onglets).length || Object.keys(a.communs).length) && !confirm(t("fichier.remplacer"))) return; ecrire(r); tout(); dire(t("fichier.ouvert", { n: r.ouvrage.nom || f.name })); };
  $("effacer").onclick = () => { if (!confirm(t("fichier.effacer_sur"))) return; ecrire(vide()); for (const s of tous("[data-usage],[data-acier]")) s.value = ""; tout(); dire(t("fichier.efface")); };
  tout(); return { relire: tout, prete() {} };
}
export default null;
