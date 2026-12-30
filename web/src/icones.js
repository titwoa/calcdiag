// icones.js — pictogrammes des matériaux et des éléments, 32 × 32. Trait : couleur du texte ; remplissage : --mat-vif, la teinte vive du matériau.
const F = 'fill="var(--mat-vif)"', N = 'fill="none"', D = {
  // Matériaux
  f_ouvrage: `<path d="M5 14L16 5l11 9v13H5z" ${F}/><path d="M13 27v-7h6v7" fill="#fff"/>`,
  f_sol: `<path d="M4 9q6 -4 12 0t12 0v18H4z" ${F}/><path d="M4 16q6 -4 12 0t12 0M4 22q6 -4 12 0t12 0" ${N}/>`,
  f_pierre: `<path d="M4 18h11v8H4zM17 18h11v8H17zM10 8h12v8H10z" ${F}/>`,
  f_bois: `<circle cx="16" cy="16" r="11.500" ${F}/><circle cx="16" cy="16" r="6.500" ${N}/><circle cx="16" cy="16" r="1.800" ${N}/>`,
  f_beton: `<rect x="5" y="7" width="22" height="18" rx="1.500" ${F}/><g fill="currentColor" stroke="none"><circle cx="10" cy="20" r="2"/><circle cx="16" cy="20" r="2"/><circle cx="22" cy="20" r="2"/></g><path d="M9 12h4M18 11h5" ${N}/>`,
  f_acier: `<path d="M6 5h20v5h-7.500v12H26v5H6v-5h7.500V10H6z" ${F}/>`,
  // Éléments
  ouvrage: `<rect x="6" y="6" width="20" height="22" rx="2" ${F}/><path d="M12 3.500h8v5h-8z" fill="#fff"/><path d="M10.500 15l2 2l3 -4M10.500 22l2 2l3 -4M19 15.500h3.500M19 22.500h3.500" ${N}/>`,
  descente: `<path d="M4 6h24v4H4zM10 24h12v4H10z" ${F}/><path d="M16 12v9M12.500 17.500L16 21l3.500 -3.500" ${N}/>`,
  portance: `<path d="M12 4h8v7h5v5H7v-5h5z" ${F}/><path d="M9 27v-7M16 27v-7M23 27v-7M7 22l2 -2l2 2M14 22l2 -2l2 2M21 22l2 -2l2 2" ${N}/>`,
  solive: `<path d="M3 13l5 -4h21v9l-5 4H3z" ${F}/><path d="M3 13h21v9M24 13l5 -4M7 16.500h8M11 19h9" ${N}/>`,
  dallage: `<path d="M3 9h26v7H3z" ${F}/><path d="M16 9v7" ${N}/><g fill="currentColor" stroke="none"><circle cx="7" cy="21" r="1.300"/><circle cx="13" cy="24" r="1.300"/><circle cx="19" cy="21" r="1.300"/><circle cx="25" cy="24" r="1.300"/></g>`,
  plancher: `<path d="M3 8h26v6h-3v11h-5V14H11v11H6V14H3z" ${F}/>`,
  poutrelles: `<path d="M3 7h26v4H3z" ${F}/><path d="M8 11h16l-2 9H10z" fill="#fff"/><circle cx="13" cy="15.500" r="1.600" ${N}/><circle cx="19" cy="15.500" r="1.600" ${N}/><path d="M4 11h3v9h2v4H3v-4h1zM25 11h3v9h1v4h-6v-4h2z" ${F}/>`,
  poutre: `<path d="M3 10h26v7H3z" ${F}/><path d="M6 17l-3 6h6zM26 17l-3 6h6z" fill="#fff"/><path d="M16 2v5M13.500 5L16 7.500L18.500 5" ${N}/>`,
  poteau: `<path d="M12 7h8v18h-8z" ${F}/><path d="M7 3h18v4H7zM7 25h18v4H7z" fill="#fff"/><path d="M12 12h8M12 16h8M12 20h8" ${N}/>`,
  semelle: `<path d="M12.500 4h7v13H28v8H4v-8h8.500z" ${F}/><path d="M7 21.500h18" ${N}/>`,
  linteau: `<path d="M3 3h26v26h-7V15H10v14H3z" fill="#fff"/><path d="M3 7h26M9 3v4M18 3v4M25 3v4M3 20h7M22 20h7M3 25h7M22 25h7" ${N} stroke-width="1.300"/><path d="M5 10.500h22v5H5z" ${F}/>`,
  mur: `<path d="M9 3h14v26H9z" fill="#fff"/><path d="M9 7.500h14M9 12h14M9 16.500h14M9 21h14M9 25.500h14M16 3v4.500M13 7.500V12M19 7.500V12M16 12v4.500M13 16.500V21M19 16.500V21M16 21v4.500" ${N} stroke-width="1.300"/><path d="M23 9.500h7v5h-7z" ${F}/>`,
  filante: `<path d="M4 5h24v13H4z" fill="#fff"/><path d="M4 9.300h24M4 13.600h24M12 5v4.300M20 5v4.300M8 9.300v4.300M16 9.300v4.300M24 9.300v4.300M12 13.600V18M20 13.600V18" ${N} stroke-width="1.300"/><path d="M2.500 18h27v8h-27z" ${F}/>`,
  arc: `<path d="M3 27V19a13 13 0 0 1 26 0v8h-6v-8a7 7 0 0 0-14 0v8z" ${F}/><path d="M3.500 17l6 1M8 9l4 4M16 6v6M24 9l-4 4M28.500 17l-6 1" ${N}/>`,
  soutenement: `<path d="M14 5h15v22H14z" fill="#fff"/><path d="M17 10h2M23 9h2M20 15h2M25 17h2M19 21h2" ${N}/><path d="M10 5h4v17h11v5H4v-5h6z" ${F}/>`,
  plancherbois: `<path d="M3 6h26v4H3z" fill="#fff"/><path d="M5 10h4v6H5zM14 10h4v6h-4zM23 10h4v6h-4z" ${F}/><path d="M3 16h26v7H3z" ${F}/><path d="M4 23h5v6H4zM23 23h5v6h-5z" fill="#fff"/>`,
  feu: `<path d="M16 3c1 5 8 8 8 16a8 8 0 0 1-16 0c0-4 2-6 3-9c1 2 2 3 3 3c1-3 0-6 2-10z" ${F}/><path d="M16 27a4 4 0 0 1-4-4c0-3 3-4 4-7c1 3 4 4 4 7a4 4 0 0 1-4 4z" fill="#fff"/>`,
  continue: `<path d="M3 11h26v6H3z" ${F}/><path d="M6 17l-3 6h6zM16 17l-3 6h6zM26 17l-3 6h6z" fill="#fff"/><path d="M3 13h26M3 15h26" ${N} stroke-width="1"/>`,
  assemblage: `<path d="M3 9h17v14H3z" ${F}/><path d="M12 12h17v8H12z" fill="#fff"/><g fill="currentColor" stroke="none"><circle cx="14.500" cy="16" r="1.500"/><circle cx="18" cy="16" r="1.500"/></g><path d="M23 16h5M26 13.500L28.500 16L26 18.500" ${N}/>`,
  profile: `<path d="M6 5h20v5h-7.500v12H26v5H6v-5h7.500V10H6z" ${F}/>`,
  longrine: `<path d="M3 8h26v9H3z" ${F}/><path d="M3 11h26M3 14h26" ${N}/><path d="M5 20h4v6H5zM14 20h4v6h-4zM23 20h4v6h-4z" fill="#fff"/>`,
};
export const icone = (id, classe = "") => { if (!D[id]) throw new Error(`Pictogramme absent de src/icones.js : ${id}`); return `<svg class="ic ${classe}" viewBox="0 0 32 32" aria-hidden="true" fill="none" stroke="currentColor" stroke-width="1.800" stroke-linejoin="round" stroke-linecap="round">${D[id]}</svg>`; };
