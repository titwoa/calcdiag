import { defineConfig } from 'astro/config';
import { execFileSync } from 'node:child_process';

// Deux sorties depuis les mêmes sources :
// - le site : une page par élément, dossier dist/, pour un hébergement (GitHub Pages) ;
// - SEUL=1 : un seul fichier HTML à onglets, dossier dist-seul/, qui s'ouvre d'un double-clic sans connexion.
// ADRESSE et BASE sont donnés par GitHub au moment de la publication (.github/workflows/publier.yml).
const seul = !!process.env.SEUL;
// Version du programme : commit et date, écrits au pied des pages et dans la note en PDF. « modifie » : des sources ont changé depuis ce commit.
const git = (...a) => { try { return execFileSync('git', a, { encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim(); } catch { return ''; } };
const version = { commit: git('rev-parse', '--short=7', 'HEAD'), date: git('log', '-1', '--format=%cs'), modifie: !!git('status', '--porcelain', '--', 'src', 'textes') };
export default defineConfig({
  site: process.env.ADRESSE || undefined,
  base: seul ? '/' : process.env.BASE || '/',
  publicDir: seul ? './aucun' : './public',      // le fichier unique renvoie aux guides PDF rangés à côté de lui
  outDir: seul ? './dist-seul' : './dist',
  devToolbar: { enabled: false },
  build: seul ? { inlineStylesheets: 'always', format: 'file' } : { format: 'directory' },
  vite: { define: { __SEUL__: JSON.stringify(seul), __VERSION__: JSON.stringify(version) }, optimizeDeps: { exclude: ['@myriaddreamin/typst.ts', '@myriaddreamin/typst-ts-web-compiler'] }, build: seul ? { assetsInlineLimit: 1_000_000 } : {} },
});
