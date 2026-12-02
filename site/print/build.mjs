#!/usr/bin/env node
// site/print/build.mjs — the print edition of "Twice is almost once", from the page's own HTML.
//
//   npm run pdf          build the site, paginate /print/, write out/twice-is-almost-once.pdf
//   npm run proof        … and page PNGs and contact sheets in out/proof/
//   npm run pdf:reuse    skip the site build (reuse site/web/build) — for CSS iteration
//
// Flags: --skip-build  --proof  --strict (warnings fail)  --keep-open  --release (also copy the
//        PDF to site/print/twice-is-almost-once.pdf, the committed copy)
//
//   1. `npm run build` in site/web (the page's own build: it writes the slug from git and
//      lean/STATUS.md, then prerenders every route, /print/ included).
//   2. Serve site/web/build on a throwaway localhost port.
//   3. Headless Chromium opens /print/, waits for <html data-print-ready="1"> (the halftone still
//      of the ball is drawn by WebGL first), injects Paged.js 0.4.3 and paginate.js, paginates.
//   4. Checks: page errors, content off a page, figures split, type below 6.5 pt, fonts not
//      embedded or not ours, raster images other than the ball, trim size.
//   5. Chromium prints; pdf-lib adds bookmarks, metadata and the facing-page layout.
//   6. --proof: pdftoppm and ImageMagick montage → out/proof/ (pages and contact sheets).

import { spawnSync, execFileSync } from 'node:child_process';
import fs from 'node:fs';
import http from 'node:http';
import path from 'node:path';
import { fileURLToPath } from 'node:url';
import { chromium } from 'playwright';
import { PDFDocument, PDFName, PDFNumber, PDFNull, PDFHexString } from 'pdf-lib';

const HERE = path.dirname(fileURLToPath(import.meta.url));
const WEB = path.resolve(HERE, '..', 'web');
const OUTDIR = path.join(HERE, 'out');
const OUT = path.join(OUTDIR, 'twice-is-almost-once.pdf');
const PROOF = path.join(OUTDIR, 'proof');
const RELEASE = path.join(HERE, 'twice-is-almost-once.pdf');
const args = process.argv.slice(2);
const flag = (f) => args.includes(`--${f}`);

const t0 = Date.now();
const log = (...m) => console.log(`\x1b[2m[print ${((Date.now() - t0) / 1000).toFixed(1).padStart(5)}s]\x1b[0m`, ...m);
const die = (msg) => { console.error(`\n\x1b[31m✗ print build failed:\x1b[0m ${msg}\n`); process.exit(1); };
const warnings = [];
const warn = (m) => { warnings.push(m); console.warn(`\x1b[33m  ! ${m}\x1b[0m`); };
fs.mkdirSync(OUTDIR, { recursive: true });

// ── 1. build the site ─────────────────────────────────────────────────────────────
// A release prints "built from <commit>" on every page: that commit must be the whole source of the
// PDF, so the tree must be clean (the PDF itself and the cover renders aside) and the site rebuilt.
if (flag('release')) {
	if (flag('skip-build')) die('--release rebuilds the site (the slug must name the current commit); drop --skip-build');
	const dirty = execFileSync('git', ['status', '--porcelain'], { cwd: HERE, encoding: 'utf8' })
		.split('\n').filter((l) => l.trim() && !/site\/print\/twice-is-almost-once\.pdf$|design\/renders\/pdf\//.test(l));
	if (dirty.length) die(`--release needs a clean tree, so that "built from <commit>" is true; commit first:\n  ${dirty.join('\n  ')}`);
}
if (!flag('skip-build')) {
	if (!fs.existsSync(path.join(WEB, 'node_modules'))) die('site/web/node_modules is missing: run `npm install` in site/web first.');
	log('building the site (npm run build in site/web)…');
	const r = spawnSync('npm', ['run', 'build'], { cwd: WEB, encoding: 'utf8', maxBuffer: 256 << 20 });
	fs.writeFileSync(path.join(OUTDIR, 'site-build.log'), `${r.stdout}${r.stderr}`);
	if (r.status !== 0) die(`site build failed (log: out/site-build.log)\n${(r.stdout + r.stderr).split('\n').slice(-30).join('\n')}`);
}
const BUILD = path.join(WEB, 'build');
if (!fs.existsSync(path.join(BUILD, 'print.html')) && !fs.existsSync(path.join(BUILD, 'print', 'index.html'))) die('the site build has no /print/ page.');

// ── 2. serve ──────────────────────────────────────────────────────────────────────
const MIME = { '.html': 'text/html; charset=utf-8', '.js': 'text/javascript', '.css': 'text/css', '.json': 'application/json', '.svg': 'image/svg+xml', '.png': 'image/png', '.woff2': 'font/woff2', '.ttf': 'font/ttf', '.otf': 'font/otf' };
const server = http.createServer((req, res) => {
	const u = decodeURIComponent(new URL(req.url, 'http://x').pathname);
	let f = path.join(BUILD, path.normalize(u).replace(/^(\.\.[/\\])+/, ''));
	if (!f.startsWith(BUILD)) { res.writeHead(403).end(); return; }
	if (fs.existsSync(`${f}.html`)) f = `${f}.html`;
	else if (fs.existsSync(f) && fs.statSync(f).isDirectory()) f = path.join(f, 'index.html');
	if (!fs.existsSync(f)) { res.writeHead(404).end('not found'); return; }
	res.writeHead(200, { 'content-type': MIME[path.extname(f)] ?? 'application/octet-stream', 'cache-control': 'no-store' });
	fs.createReadStream(f).pipe(res);
});
await new Promise((r) => server.listen(0, '127.0.0.1', r));
const base = `http://127.0.0.1:${server.address().port}`;

// ── 3–5. paginate, check, print ───────────────────────────────────────────────────
let raw, result;
try {
	// WebGL in headless Chromium (SwiftShader) for the halftone still of the ball
	const browser = await chromium.launch({ args: ['--font-render-hinting=none', '--disable-lcd-text', '--enable-unsafe-swiftshader', '--use-angle=swiftshader'] });
	const context = await browser.newContext({ viewport: { width: 1400, height: 1000 }, deviceScaleFactor: 1, colorScheme: 'light', reducedMotion: 'reduce', locale: 'en-GB' });
	const page = await context.newPage();
	const errors = [];
	page.on('pageerror', (e) => errors.push(`page error: ${e.message}`));
	page.on('console', (m) => {
		const t = m.text();
		if (m.type() === 'error') errors.push(`console error: ${t}`);
		else if (m.type() === 'warning' && !/Unable to layout/.test(t)) warn(`console: ${t}`);
	});
	page.on('requestfailed', (r) => errors.push(`request failed: ${r.url()}`));
	page.on('response', (r) => { if (r.status() >= 400) errors.push(`HTTP ${r.status()}: ${r.url()}`); });
	log('opening /print/ …');
	await page.goto(`${base}/print`, { waitUntil: 'networkidle', timeout: 120000 });
	try {
		await page.waitForFunction(() => document.documentElement.dataset.printReady === '1', null, { timeout: 120000 });
	} catch { die(`/print/ never became ready\n${errors.join('\n')}`); }
	if (errors.length) die(`the print page reported errors:\n  ${errors.join('\n  ')}`);
	const hasBall = await page.evaluate(() => !!document.querySelector('.pe-ball img'));
	if (!hasBall) warn('no WebGL still of the ball: sheet 1 prints the vector side view only');
	log('paginating with Paged.js…');
	await page.addScriptTag({ path: path.join(HERE, 'node_modules', 'pagedjs', 'dist', 'paged.js') });
	await page.addScriptTag({ path: path.join(HERE, 'paginate.js') });
	result = await page.evaluate(() => window.__pePaginate());
	if (result.error) die(`Paged.js: ${result.error}`);
	if (result.pages > 80) die(`${result.pages} pages: a block taller than a page is repeating (see the first "runs below" warnings)\n  ${result.diagnostics.warnings.slice(0, 6).join('\n  ')}`);
	if (errors.length) die(`errors during pagination:\n  ${errors.join('\n  ')}`);
	log(`${result.pages} pages in ${(result.ms / 1000).toFixed(1)} s; smallest type ${result.diagnostics.minType.pt} pt (${result.diagnostics.minType.at})`);
	for (const w of result.diagnostics.warnings) warn(w);
	for (const e of result.diagnostics.errors) errors.push(e);
	if (errors.length) die(`layout errors:\n  ${errors.join('\n  ')}`);
	log('printing to PDF…');
	raw = await page.pdf({ preferCSSPageSize: true, printBackground: true, tagged: true, outline: false, displayHeaderFooter: false });
	if (flag('keep-open')) { log('--keep-open: Ctrl-C to quit'); await new Promise(() => {}); }
	await browser.close();
} finally {
	server.close();
}

// pdf-lib: bookmarks, metadata, facing pages
{
	const pdf = await PDFDocument.load(raw, { updateMetadata: false });
	const pages = pdf.getPages();
	if (pages.length !== result.pages) die(`Chromium printed ${pages.length} pages but Paged.js laid out ${result.pages}.`);
	const { width: W, height: H } = pages[0].getSize();
	const mm = (pt) => pt / 72 * 25.4;
	if (Math.abs(mm(W) - result.trim.w) > 0.3 || Math.abs(mm(H) - result.trim.h) > 0.3) die(`PDF page ${mm(W).toFixed(1)} × ${mm(H).toFixed(1)} mm, not the trim ${result.trim.w} × ${result.trim.h} mm.`);
	const ctx = pdf.context;
	const items = result.outline;
	if (items.length) {
		const outlinesRef = ctx.nextRef();
		const refs = items.map(() => ctx.nextRef());
		items.forEach((it, k) => {
			const top = H - it.y * 0.75;
			const d = ctx.obj({ Title: PDFHexString.fromText(it.title), Parent: outlinesRef, Dest: [pages[Math.min(it.page, pages.length - 1)].ref, PDFName.of('XYZ'), PDFNull, PDFNumber.of(Math.max(0, Math.min(H, top + 6))), PDFNull] });
			if (k > 0) d.set(PDFName.of('Prev'), refs[k - 1]);
			if (k < items.length - 1) d.set(PDFName.of('Next'), refs[k + 1]);
			ctx.assign(refs[k], d);
		});
		ctx.assign(outlinesRef, ctx.obj({ Type: 'Outlines', First: refs[0], Last: refs[refs.length - 1], Count: PDFNumber.of(items.length) }));
		pdf.catalog.set(PDFName.of('Outlines'), outlinesRef);
		pdf.catalog.set(PDFName.of('PageMode'), PDFName.of('UseOutlines'));
	}
	pdf.catalog.set(PDFName.of('PageLayout'), PDFName.of('TwoPageRight'));
	pdf.catalog.set(PDFName.of('ViewerPreferences'), ctx.obj({ DisplayDocTitle: true }));
	const slug = JSON.parse(fs.readFileSync(path.join(WEB, 'src', 'lib', 'slug.json'), 'utf8'));
	const when = process.env.SOURCE_DATE_EPOCH ? new Date(+process.env.SOURCE_DATE_EPOCH * 1000) : new Date(`${slug.checked}T12:00:00Z`);
	pdf.setTitle(result.meta.title, { showInWindowTitleBar: true });
	pdf.setSubject(result.meta.subtitle);
	pdf.setKeywords(['positive maps', 'idempotent', 'Jordan algebras', 'JB-algebras', 'Lean 4', 'formal proof']);
	pdf.setCreator(`site/print/build.mjs (${slug.branch} ${slug.commit}): SvelteKit HTML, Paged.js 0.4.3, headless Chromium`);
	pdf.setProducer('Chromium (Skia/PDF) + pdf-lib');
	pdf.setLanguage('en-GB');
	pdf.setCreationDate(when);
	pdf.setModificationDate(when);
	fs.writeFileSync(OUT, await pdf.save({ useObjectStreams: false }));
}

// ── checks on the written PDF ─────────────────────────────────────────────────────
const families = (() => {
	let out;
	try { out = execFileSync('pdffonts', [OUT], { encoding: 'utf8' }); } catch { warn('pdffonts not available'); return []; }
	const rows = out.split('\n').slice(2).filter(Boolean).map((r) => ({ name: r.slice(0, 37).trim(), emb: r.slice(37).trim().split(/\s+/).filter((c) => c === 'yes' || c === 'no')[0] === 'yes' }));
	const notEmb = rows.filter((f) => !f.emb);
	if (notEmb.length) die(`fonts not embedded: ${notEmb.map((f) => f.name).join(', ')}`);
	const fams = [...new Set(rows.map((f) => f.name.replace(/^[A-Z]{6}\+/, '').replace(/[-,].*$/, '')))].sort();
	const strays = fams.filter((f) => !/^(Jost|Commissioner|CutiveMono|Cutive|NotoSansMath|NotoSansMono)/i.test(f));
	if (strays.length) warn(`fonts other than the edition's three faces and the maths fallback: ${strays.join(', ')}`);
	return fams;
})();
{
	const bin = fs.readFileSync(OUT).toString('latin1');
	const images = (bin.match(/\/Subtype\s*\/Image/g) ?? []).length;
	if (images > 2) warn(`${images} raster image objects in the PDF (expected only the halftone still of the ball and its mask): something was flattened`);
}
const kb = Math.round(fs.statSync(OUT).size / 1024);
fs.writeFileSync(path.join(OUTDIR, 'report.json'), JSON.stringify({ pages: result.pages, kb, fonts: families, warnings, diagnostics: result.diagnostics, kinds: result.kinds, outline: result.outline }, null, 1));
log(`wrote ${path.relative(process.cwd(), OUT)}: ${result.pages} pages, ${kb} kB; fonts: ${families.join(', ')}`);

if (flag('proof')) {
	fs.rmSync(PROOF, { recursive: true, force: true });
	fs.mkdirSync(path.join(PROOF, 'pages'), { recursive: true });
	execFileSync('pdftoppm', ['-r', '110', '-png', OUT, path.join(PROOF, 'pages', 'p')]);
	execFileSync('pdftoppm', ['-r', '40', '-png', OUT, path.join(PROOF, 'thumb')]);
	const thumbs = fs.readdirSync(PROOF).filter((f) => f.startsWith('thumb') && f.endsWith('.png')).sort().map((f) => path.join(PROOF, f));
	// ink on each page, measured: the share of the text block (21 mm top, 22 mm bottom, 15/19 mm
	// sides) whose pixels differ from the paper by more than 8 %, in the rendered page
	const W40 = (189 / 25.4) * 40, H40 = (246 / 25.4) * 40, mm = 40 / 25.4;
	const ink = thumbs.map((t, i) => {
		const crop = `${Math.round((155 * mm))}x${Math.round((203 * mm))}+${Math.round(17 * mm)}+${Math.round(21 * mm)}`;
		const v = execFileSync('convert', [t, '-crop', crop, '+repage', '-fuzz', '8%', '-fill', 'white', '-opaque', '#f3f1eb', '-colorspace', 'gray', '-threshold', '99%', '-format', '%[fx:1-mean]', 'info:'], { encoding: 'utf8' });
		return { page: i + 1, kind: result.kinds[i] ?? '', ink: +Number(v).toFixed(3) };
	});
	void W40; void H40;
	for (const f of ink) if (f.kind !== 'cover' && f.ink < 0.004) warnings.push(`p. ${f.page}: almost no ink in the text block (${(f.ink * 100).toFixed(1)} %)`);
	const rep = JSON.parse(fs.readFileSync(path.join(OUTDIR, 'report.json'), 'utf8'));
	rep.ink = ink; rep.warnings = warnings;
	fs.writeFileSync(path.join(OUTDIR, 'report.json'), JSON.stringify(rep, null, 1));
	log(`ink in the text block: ${ink.map((f) => Math.round(f.ink * 100)).join(' ')} (%, by page)`);
	const blank = path.join(PROOF, 'blank.png');
	execFileSync('convert', [thumbs[0], '-fill', '#5d5f63', '-colorize', '100', blank]);
	execFileSync('montage', [blank, ...thumbs, '-tile', '8x', '-geometry', '+1+10', '-background', '#5d5f63', path.join(PROOF, 'contact-sheet.png')]);
	for (const f of [...thumbs, blank]) fs.rmSync(f);
	log(`proof: ${path.relative(process.cwd(), PROOF)}/contact-sheet.png and pages/`);
}
if (flag('release')) { fs.copyFileSync(OUT, RELEASE); log(`copied to ${path.relative(process.cwd(), RELEASE)}`); }
if (warnings.length) {
	console.warn(`\n\x1b[33m${warnings.length} warning(s)\x1b[0m (out/report.json)`);
	if (flag('strict')) die('--strict: warnings are errors.');
}
console.log(`\x1b[32m✓ ${OUT}\x1b[0m (${((Date.now() - t0) / 1000).toFixed(0)} s)`);
