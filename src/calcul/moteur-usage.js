// moteur-usage.js — charges mobiles d'un plancher, à leur place la plus défavorable : essieu de chariot élévateur (EN 1991-1-1, 6.3.2.3) et charge concentrée de l'usage, Qk (6.2.1 (3), 6.3.1.2).
// Classes FL 1 à FL 6 : essieu chargé (kN, tableau 6.6) et voie (m, tableau 6.5). Au-delà de 110 kN à vide, la norme demande une étude (6.3.2.3 (5)).
export const CLASSES = { FL1: [26, .85], FL2: [40, .95], FL3: [63, 1], FL4: [90, 1.2], FL5: [140, 1.5], FL6: [170, 1.8] };
export const PHI = { pneus: 1.4, pleins: 2 }, ROUE = .2, CARRE = .05;   // effet dynamique, 6.3.2.3 (4) ; roue de 20 cm (figure 6.1) ; Qk sur 5 cm de côté (6.3.1.2 (5), note)
export const TRAFIC = { courant: 1.2, intense: 1.4 }, DYN = 1.15;       // dallage : DTU 13.3 de 2005, 6.2.1 et 6.2.2 ; ne se cumulent pas avec PHI
export const CHARIOT = ["non", ...Object.keys(CLASSES), "autre"], PNEUS = Object.keys(PHI), TRAFICS = Object.keys(TRAFIC);
export const chariotDe = (E, C) => { if (!C.chariot || C.chariot === "non") return null; const [axe, voie] = CLASSES[C.chariot] || [E.essieu, E.voie]; return { axe, voie, phi: PHI[C.pneus] || PHI.pneus, sol: (TRAFIC[C.trafic] || TRAFIC.courant) * DYN }; };
// Champs cachés tant que rien n'est demandé ; « seulement » : le bloc ne sert que dans ces cas de charge
export const cachesUsage = (C, mode, seulement) => seulement && !seulement.includes(mode) ? ["chariot", "pneus", "essieu", "voie", "Qk"] : [...(C.chariot === "autre" ? [] : ["essieu", "voie"]), ...(C.chariot === "non" ? ["pneus", "trafic"] : [])];
// La vérification la plus chargée parmi plusieurs positions, avec l'état le moins sûr du lot ; d : ce qui commande
export function resume(id, lots, ids, ou) {
  const l = lots.flat().filter(v => v.r && (!ids || ids.includes(v.id))); if (!l.length) return [];
  const p = l.reduce((a, b) => b.taux > a.taux ? b : a), e = l.find(v => v.etat === "hors") || l.find(v => v.etat);
  return [{ id, ...(ou || p.ou ? { ou: ou || p.ou } : {}), d: p.id, taux: p.taux, a: p.a, b: p.b, u: p.u, r: 1, ...(e ? { etat: e.etat, ...(e.motifs ? { motifs: e.motifs } : {}) } : {}) }];
}
