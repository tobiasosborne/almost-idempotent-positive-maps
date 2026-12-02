#!/usr/bin/env node
// site/print/build.mjs — the print edition of "Twice is almost once", from the page's own HTML.
//
//   npm run pdf          build the site, paginate /print/, write out/twice-is-almost-once.pdf
//   npm run proof        … and page PNGs and contact sheets in out/proof/
//   npm run pdf:reuse    skip the site build (reuse site/web/build) — for CSS iteration
//
// Flags: --skip-build  --proof  --strict (warnings fail)  --keep-open
//        --cover <study>  print with that cover (decls, holes, map, ball, twice) instead of the
//                         edition's own (EDITION.cover in site/web/src/lib/print/edition.ts)
//        --covers         print the edition five times, once with each cover, to out/edition/
//        --release        --covers, then copy the edition's own to site/print/twice-is-almost-once.pdf
//                         (the committed copy) and all five, with a small picture of each cover, to
//                         site/web/static/edition/ (not committed), and build the site once more so
//                         that the page offers them. The page deals one of the five at random.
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
const EDDIR = path.join(OUTDIR, 'edition');
const STATIC = path.join(WEB, 'static', 'edition');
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
const opt = (f) => { const i = args.indexOf(`--${f}`); return i >= 0 ? args[i + 1] : undefined; };
const { EDITION, STUDIES, editionFile } = await import(path.join(WEB, 'src', 'lib', 'print', 'edition.ts'));
const ALL = flag('covers') || flag('release');
const ONE = opt('cover') ?? EDITION.cover;
if (!STUDIES.includes(ONE)) die(`--cover ${ONE}: the covers are ${STUDIES.join(', ')}`);
if (ALL && opt('cover')) die('--covers and --release print every cover; drop --cover');

// ── 1. build the site ─────────────────────────────────────────────────────────────
// A release prints "built from <commit>" on every page: that commit must be the whole source of the
// PDF, so site/ and lean/ must be clean (the PDF itself aside) and the site rebuilt.
if (flag('release')) {
	if (flag('skip-build')) die('--release rebuilds the site (the slug must name the current commit); drop --skip-build');
	// only what the PDF is made from: site/ (words, figures, data, design) and lean/ (the recorded check)
	const ROOT = path.resolve(HERE, '..', '..');
	const dirty = execFileSync('git', ['status', '--porcelain', '--', 'site', 'lean'], { cwd: ROOT, encoding: 'utf8' })
		.split('\n').filter((l) => l.trim() && !/site\/print\/twice-is-almost-once\.pdf$|design\/renders\/(pdf|critique-\d+)\//.test(l));
	if (dirty.length) die(`--release needs a clean tree, so that "built from <commit>" is true; commit first:\n  ${dirty.join('\n  ')}`);
}
// AIPM_BUILD names another output folder for the site (site/web/vite.config.ts reads it too), so a
// trial build leaves a site being served from site/web/build alone.
const BUILD = path.join(WEB, process.env.AIPM_BUILD || 'build');
function buildSite() {
	if (!fs.existsSync(path.join(WEB, 'node_modules'))) die('site/web/node_modules is missing: run `npm install` in site/web first.');
	log(`building the site (npm run build in site/web → ${path.basename(BUILD)}/)…`);
	const r = spawnSync('npm', ['run', 'build'], { cwd: WEB, encoding: 'utf8', maxBuffer: 256 << 20 });
	fs.writeFileSync(path.join(OUTDIR, 'site-build.log'), `${r.stdout}${r.stderr}`);
	if (r.status !== 0) die(`site build failed (log: out/site-build.log)\n${(r.stdout + r.stderr).split('\n').slice(-30).join('\n')}`);
}
if (!flag('skip-build')) buildSite();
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

// ── 3–6. paginate, check, print, proof: once for each cover asked for ───────────────────────
/** Print the edition with the cover `study` to `out`; with `proof`, its pages and contact sheet too. */
async function make(study, out, proof) {
	let raw, result;
	{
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
		log(`cover ${study}: opening /print/ …`);
		await page.goto(`${base}/print?cover=${study}`, { waitUntil: 'networkidle', timeout: 120000 });
		try {
			await page.waitForFunction(() => document.documentElement.dataset.printReady === '1', null, { timeout: 120000 });
		} catch { die(`/print/ never became ready\n${errors.join('\n')}`); }
		if (errors.length) die(`the print page reported errors:\n  ${errors.join('\n  ')}`);
		const shown = await page.evaluate(() => [document.documentElement.dataset.cover, document.querySelector('.pe-cover')?.className ?? '']);
		if (shown[0] !== study || !shown[1].includes(`pe-cover-${study}`)) die(`asked for the cover ${study}, the page shows ${shown.join(' / ')}`);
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
		fs.writeFileSync(out, await pdf.save({ useObjectStreams: false }));
	}

	// ── checks on the written PDF ─────────────────────────────────────────────────────
	const families = (() => {
		let listed;
		try { listed = execFileSync('pdffonts', [out], { encoding: 'utf8' }); } catch { warn('pdffonts not available'); return []; }
		const rows = listed.split('\n').slice(2).filter(Boolean).map((r) => ({ name: r.slice(0, 37).trim(), emb: r.slice(37).trim().split(/\s+/).filter((c) => c === 'yes' || c === 'no')[0] === 'yes' }));
		const notEmb = rows.filter((f) => !f.emb);
		if (notEmb.length) die(`fonts not embedded: ${notEmb.map((f) => f.name).join(', ')}`);
		const fams = [...new Set(rows.map((f) => f.name.replace(/^[A-Z]{6}\+/, '').replace(/[-,].*$/, '')))].sort();
		const strays = fams.filter((f) => !/^(Jost|Commissioner|CutiveMono|Cutive|NotoSansMath|NotoSansMono)/i.test(f));
		if (strays.length) warn(`fonts other than the edition's three faces and the maths fallback: ${strays.join(', ')}`);
		return fams;
	})();
	{
		const bin = fs.readFileSync(out).toString('latin1');
		const images = (bin.match(/\/Subtype\s*\/Image/g) ?? []).length;
		// the ball's halftone still and its mask; on the covers that print the title twice, the title's
		// second impression, an image of the first (Cover.svelte), so that the title is read out once
		const allowed = 2 + (study === 'ball' || study === 'twice' ? 1 : 0);
		if (images > allowed) warn(`${images} raster image objects in the PDF (expected ${allowed}: the halftone still of the ball and its mask${allowed > 2 ? ', the second impression of the title' : ''}): something was flattened`);
	}
	const kb = Math.round(fs.statSync(out).size / 1024);
	if (study === EDITION.cover || !ALL) fs.writeFileSync(path.join(OUTDIR, 'report.json'), JSON.stringify({ cover: study, pages: result.pages, kb, fonts: families, warnings, diagnostics: result.diagnostics, kinds: result.kinds, outline: result.outline }, null, 1));
	log(`wrote ${path.relative(process.cwd(), out)}: ${result.pages} pages, ${kb} kB; fonts: ${families.join(', ')}`);

	if (proof) {
		fs.rmSync(PROOF, { recursive: true, force: true });
		fs.mkdirSync(path.join(PROOF, 'pages'), { recursive: true });
		execFileSync('pdftoppm', ['-r', '110', '-png', out, path.join(PROOF, 'pages', 'p')]);
		execFileSync('pdftoppm', ['-r', '40', '-png', out, path.join(PROOF, 'thumb')]);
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
	return { study, file: path.basename(out), pages: result.pages, kb };
}

const made = [];
if (ALL) {
	fs.rmSync(EDDIR, { recursive: true, force: true });
	fs.mkdirSync(EDDIR, { recursive: true });
	// the edition's own cover last, so that out/report.json and out/proof/ are its
	for (const s of [...STUDIES.filter((x) => x !== EDITION.cover), EDITION.cover]) made.push(await make(s, path.join(EDDIR, editionFile(s)), flag('proof') && s === EDITION.cover));
	fs.copyFileSync(path.join(EDDIR, editionFile(EDITION.cover)), OUT);
	const counts = [...new Set(made.map((m) => m.pages))];
	if (counts.length > 1) die(`the five covers gave different page counts: ${made.map((m) => `${m.study} ${m.pages}`).join(', ')}`);
	// a small picture of each cover (the first page), for the page that deals them
	for (const m of made) {
		execFileSync('pdftoppm', ['-f', '1', '-l', '1', '-scale-to-x', '420', '-scale-to-y', '-1', '-jpeg', '-jpegopt', 'quality=84', '-singlefile', path.join(EDDIR, m.file), path.join(EDDIR, `cover-${m.study}`)]);
		m.picture = `cover-${m.study}.jpg`;
	}
	made.sort((a, b) => STUDIES.indexOf(a.study) - STUDIES.indexOf(b.study));
	const slug = JSON.parse(fs.readFileSync(path.join(WEB, 'src', 'lib', 'slug.json'), 'utf8'));
	fs.writeFileSync(path.join(EDDIR, 'edition.json'), JSON.stringify({ commit: slug.commit, pages: counts[0], own: EDITION.cover, covers: made }, null, 1));
	log(`five covers in ${path.relative(process.cwd(), EDDIR)}/: ${made.map((m) => `${m.study} ${m.kb} kB`).join(', ')}`);
} else {
	made.push(await make(ONE, OUT, flag('proof')));
}
server.close();

if (flag('release')) {
	fs.copyFileSync(OUT, RELEASE);
	log(`copied to ${path.relative(process.cwd(), RELEASE)}`);
	fs.rmSync(STATIC, { recursive: true, force: true });
	fs.cpSync(EDDIR, STATIC, { recursive: true });
	log(`copied the five covers to ${path.relative(process.cwd(), STATIC)}/`);
	buildSite(); // again, so that the page offers the edition just printed
}
if (warnings.length) {
	console.warn(`\n\x1b[33m${warnings.length} warning(s)\x1b[0m (out/report.json)`);
	if (flag('strict')) die('--strict: warnings are errors.');
}
console.log(`\x1b[32m✓ ${OUT}\x1b[0m (${((Date.now() - t0) / 1000).toFixed(0)} s)`);
