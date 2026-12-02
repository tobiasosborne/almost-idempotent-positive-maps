#!/usr/bin/env node
// site/print/covers.mjs — render the cover studies (/print/covers) to PNG for comparison:
// design/renders/pdf/cover-<study>.png at 150 dpi and cover-studies.png side by side.
// Needs a built site (npm run build in site/web, or a previous `npm run pdf`).
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { execFileSync } from 'node:child_process';
import { chromium } from 'playwright';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const BUILD = path.resolve(HERE, '..', 'web', 'build');
const OUT = path.resolve(HERE, '..', '..', 'design', 'renders', 'pdf');
fs.mkdirSync(OUT, { recursive: true });
const MIME = { '.html': 'text/html', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.ttf': 'font/ttf', '.png': 'image/png', '.svg': 'image/svg+xml' };
const server = http.createServer((req, res) => {
	let f = path.join(BUILD, decodeURIComponent(new URL(req.url, 'http://x').pathname));
	if (fs.existsSync(f) && fs.statSync(f).isDirectory()) f = path.join(f, 'index.html');
	else if (!fs.existsSync(f) && fs.existsSync(`${f}.html`)) f = `${f}.html`;
	if (!fs.existsSync(f)) { res.writeHead(404).end(); return; }
	res.writeHead(200, { 'content-type': MIME[path.extname(f)] ?? 'application/octet-stream' });
	fs.createReadStream(f).pipe(res);
});
await new Promise((r) => server.listen(0, '127.0.0.1', r));
const browser = await chromium.launch({ args: ['--font-render-hinting=none', '--enable-unsafe-swiftshader', '--use-angle=swiftshader', '--ignore-gpu-blocklist'] });
const page = await browser.newPage({ viewport: { width: 4200, height: 1200 }, deviceScaleFactor: 150 / 96 });
await page.goto(`http://127.0.0.1:${server.address().port}/print/covers`, { waitUntil: 'networkidle' });
await page.evaluate(() => document.fonts.ready);
// the ball study is a WebGL still: wait for it (or for its absence to be final)
await page.waitForSelector('.pe-study[data-study="ball"] .pe-ball img', { timeout: 60000 }).catch(() => console.warn('covers: no WebGL still for the ball study'));
const files = [];
for (const s of ['decls', 'holes', 'map', 'ball', 'twice']) {
	const f = path.join(OUT, `cover-${s}.png`);
	// one study at a time, the others hidden, so no study's bleed can reach a neighbour's frame
	await page.evaluate((s) => { for (const el of document.querySelectorAll('.pe-study')) el.style.display = el.dataset.study === s ? '' : 'none'; }, s);
	// clipped to the trim: a study that bleeds is cut where the paper is cut
	const box = await page.locator(`.pe-study[data-study="${s}"] .pe-cover`).boundingBox();
	const mm = 96 / 25.4;
	await page.screenshot({ path: f, clip: { x: box.x, y: box.y, width: 189 * mm, height: 246 * mm } });
	files.push(f);
	console.log(f);
}
await browser.close();
server.close();
execFileSync('montage', [...files, '-tile', '5x', '-geometry', '+20+20', '-background', '#6b6e75', path.join(OUT, 'cover-studies.png')]);
console.log(path.join(OUT, 'cover-studies.png'));
