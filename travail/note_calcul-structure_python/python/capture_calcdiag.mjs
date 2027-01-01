// capture_calcdiag.mjs — la poutre de la note, calculée par la page Solive du site, à la largeur d'un téléphone. Ouvre web/dist/ dans Edge ou Chrome sans fenêtre. Écrit images/captures/calcdiag_*.png. Usage : node capture_calcdiag.mjs
import { spawn } from "node:child_process";
import { createServer } from "node:http";
import { existsSync, mkdtempSync, readFileSync, rmSync, statSync, writeFileSync } from "node:fs";
import { tmpdir } from "node:os";
import { extname, join } from "node:path";
const ICI = import.meta.dirname, DIST = join(ICI, "../../../web/dist"), SORTIE = join(ICI, "../images/captures");
const NAVIGATEUR = ["C:/Program Files/Google/Chrome/Application/chrome.exe", "C:/Program Files (x86)/Microsoft/Edge/Application/msedge.exe", "/usr/bin/google-chrome", "/usr/bin/chromium"].find(existsSync);
// g : 1,5 kN/m de la note, moins le poids de la poutre, que le site ajoute ; deux calculs : poutre seule, puis 5,50 m avec un renfort en U de chaque côté
const SEULE = { nature: "aucun", essence: "C18", L: "4,5", e: "2", b: "20", h: "22", g: "0,67", q: "1,5" }, RENFORCEE = { L: "5,5", nature: "U" };
const TYPES = { ".html": "text/html", ".js": "text/javascript", ".css": "text/css", ".svg": "image/svg+xml", ".webp": "image/webp", ".png": "image/png", ".woff2": "font/woff2" };
const pause = ms => new Promise(r => setTimeout(r, ms));
const serveur = createServer((q, r) => {
  let f = join(DIST, decodeURIComponent(q.url.split("?")[0])); if (existsSync(f) && statSync(f).isDirectory()) f = join(f, "index.html");
  if (!existsSync(f)) { r.writeHead(404); return r.end(); } r.writeHead(200, { "content-type": TYPES[extname(f)] ?? "application/octet-stream" }); r.end(readFileSync(f));
}).listen(0);
const profil = mkdtempSync(join(tmpdir(), "calcdiag-")), nav = spawn(NAVIGATEUR, ["--headless=new", "--remote-debugging-port=0", `--user-data-dir=${profil}`, "--no-first-run", "about:blank"], { stdio: ["ignore", "ignore", "pipe"] });
try {
  const port = await new Promise((ok, non) => { let t = ""; nav.stderr.on("data", d => { t += d; const m = t.match(/127\.0\.0\.1:(\d+)/); if (m) ok(m[1]); }); setTimeout(() => non(new Error("navigateur muet")), 20000); });
  const page = (await (await fetch(`http://127.0.0.1:${port}/json`)).json()).find(x => x.type === "page"), ws = new WebSocket(page.webSocketDebuggerUrl); await new Promise(r => ws.onopen = r);
  let n = 0; const attente = new Map(); ws.onmessage = m => { const d = JSON.parse(m.data); if (d.id) { attente.get(d.id)(d.result ?? d.error); attente.delete(d.id); } };
  const cdp = (method, params = {}) => new Promise(r => { attente.set(++n, r); ws.send(JSON.stringify({ id: n, method, params })); });
  const js = async e => { const r = await cdp("Runtime.evaluate", { expression: e, awaitPromise: true, returnByValue: true }); if (r.exceptionDetails) throw new Error(r.exceptionDetails.exception?.description); return r.result.value; };
  await cdp("Emulation.setDeviceMetricsOverride", { width: 390, height: 780, deviceScaleFactor: 2, mobile: true });
  await cdp("Page.navigate", { url: `http://127.0.0.1:${serveur.address().port}/solive/` }); await pause(2500);
  const saisir = async v => { const r = await js(`(() => { const lu = []; for (const [k, x] of Object.entries(${JSON.stringify(v)})) { const c = document.querySelector('[data-id="i_' + k + '"]') ?? [...document.querySelectorAll('.element select')].find(l => [...l.options].some(o => o.value === x)); if (!c) { lu.push(k + ' introuvable'); continue; } c.value = x; c.dispatchEvent(new Event('input', { bubbles: true })); c.dispatchEvent(new Event('change', { bubbles: true })); lu.push(k + '=' + c.value); } return lu.join(' '); })()`); await pause(700); console.log(r); if (/introuvable/.test(r)) throw new Error(r); console.log(await js(`document.querySelector('.verdict').innerText.split('\\n')[0]`)); };
  const photo = async (nom, y) => { await js(`window.scrollTo(0, ${y})`); await pause(400); writeFileSync(join(SORTIE, `${nom}.png`), Buffer.from((await cdp("Page.captureScreenshot", { format: "png" })).data, "base64")); };
  const haut = s => js(`Math.round(document.querySelector('${s}').getBoundingClientRect().top + scrollY)`);
  await saisir(SEULE); await photo("calcdiag_saisie", await haut("[data-id=i_L]") - 90); await photo("calcdiag_verdict", await haut(".verdict") - 10);
  await saisir(RENFORCEE); await photo("calcdiag_renfort", await haut(".verdict") - 10); await photo("calcdiag_boulons", await js(`(() => { const w = document.createTreeWalker(document.querySelector('.verdict'), 4); while (w.nextNode()) if (w.currentNode.textContent.trim() === 'Boulons bois-renfort') return Math.round(w.currentNode.parentElement.getBoundingClientRect().top + scrollY); })()`) - 14);
  await cdp("Browser.close");
} finally { nav.kill(); serveur.close(); await pause(500); try { rmSync(profil, { recursive: true, force: true }); } catch {} }
