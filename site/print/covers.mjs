#!/usr/bin/env node
// site/print/covers.mjs — render the three cover studies (/print/covers) to PNG for comparison:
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
const browser = await chromium.launch({ args: ['--font-render-hinting=none'] });
const page = await browser.newPage({ viewport: { width: 2600, height: 1100 }, deviceScaleFactor: 150 / 96 });
await page.goto(`http://127.0.0.1:${server.address().port}/print/covers`, { waitUntil: 'networkidle' });
await page.evaluate(() => document.fonts.ready);
const files = [];
for (const s of ['decls', 'holes', 'map']) {
	const f = path.join(OUT, `cover-${s}.png`);
	await page.locator(`.pe-study[data-study="${s}"] .pe-cover`).screenshot({ path: f });
	files.push(f);
	console.log(f);
}
await browser.close();
server.close();
execFileSync('montage', [...files, '-tile', '3x', '-geometry', '+20+20', '-background', '#6b6e75', path.join(OUT, 'cover-studies.png')]);
console.log(path.join(OUT, 'cover-studies.png'));
