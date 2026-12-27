// avis.js — prépare la question ou le commentaire d'un internaute : texte à copier, ou page GitHub déjà remplie. Rien n'est envoyé par le site.
const propre = s => (s || "").replace(/\s+/g, " ").trim();
function valeurs(page) {
  const l = [...page.querySelectorAll(".saisie .case:not([hidden])")].filter(c => !c.closest("[hidden]")).map(c => { const i = c.querySelector(".champ input"); return i && `- ${propre(c.querySelector(".nom")?.textContent)} : ${i.value} ${propre(i.parentNode.querySelector("span")?.textContent)}`.trim(); });
  const choix = [...page.querySelectorAll(".saisie select[data-choix]")].filter(s => !s.closest("[hidden]")).map(s => `- ${propre(s.closest("label")?.querySelector(".nom")?.textContent)} : ${propre(s.selectedOptions[0]?.textContent)}`);
  const mode = page.querySelector("[data-mode][aria-pressed=true]"); return [...(mode ? [`- ${propre(mode.textContent)}`] : []), ...choix, ...l.filter(Boolean)].join("\n");
}
for (const f of document.querySelectorAll("[data-avis]")) {
  const a = JSON.parse(f.dataset.avis), etat = f.querySelector("[role=status]"), zone = f.querySelector("textarea"), page = f.closest("[data-element]");
  const message = () => {
    const texte = zone.value.trim(); if (!texte) { etat.textContent = a.vide; zone.focus(); return null; }
    const taux = propre(page?.querySelector(".verdict .grand")?.textContent), plus = f.querySelector("[type=checkbox]").checked && page ? `\n\n**${a.valeurs}**\n\n${valeurs(page)}${taux ? `\n\n**${a.verdict}** : ${taux}` : ""}` : "";
    return { titre: `[${a.onglet}] ${propre(texte).slice(0, 70)}`, corps: `**${f.querySelector("select").value}**\n\n${texte}\n\n${a.page} : ${a.onglet}${a.rev ? `\n${a.revision} : ${a.rev}` : ""}${plus}` };
  };
  f.addEventListener("submit", ev => {
    ev.preventDefault(); if (!a.ouvert) return; const m = message(); if (!m) return; etat.textContent = "";
    let corps = m.corps, url; do { url = `https://github.com/${a.depot}/issues/new?${new URLSearchParams({ title: m.titre, body: corps })}`; corps = corps.slice(0, corps.length * .9 | 0); } while (url.length > 7500);   // au-delà, GitHub refuse l'adresse
    open(url, "_blank", "noopener");
  });
  f.querySelector("[data-copier]").addEventListener("click", async () => { const m = message(); if (!m) return; try { await navigator.clipboard.writeText(`${m.titre}\n\n${m.corps}`); etat.textContent = a.copie; } catch { etat.textContent = a.echec; } });
}
