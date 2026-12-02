// site/print/paginate.js — runs inside headless Chromium on the built /print/ page, after
// <html data-print-ready="1">, with paged.js (window.Paged) loaded.
//
//   window.__pePaginate() → { pages, ms, trim, meta, outline, diagnostics } | { error }
//
// It paginates the page's own HTML and CSS with the Paged.js Previewer and adds:
//   1. A pre-pass on the laid-out DOM: sentences that tell the reader to drag or press something
//      are taken out (paper has no pointer); print-only figures are moved to their place in a
//      sheet; each sheet's registration cross (printed twice, offset by its η) is remembered.
//   2. The furniture of a proof sheet, drawn on every page: the four registration crosses with
//      the second impression offset by the defect of what the page shows (0 where it shows
//      something exact), the running head (the sheet header: project name, "proof sheet n of N"),
//      the folio, and the slug line (commit, the axioms of the Lean check, the date).
//   3. An audit: content off the page, figures split across pages, type below 6.5 pt, pages
//      that are nearly empty, paragraphs broken into a single line at a page turn.
(() => {
	const PX_PER_MM = 96 / 25.4;
	const MIN_PX = 6.5 / 0.75; // 6.5 pt in CSS px
	const REG_PX = 140; // the page's registration scale: η = 1 is 140 CSS px (core/svg.ts REG_SCALE)
	const diag = { errors: [], warnings: [], notes: [], minType: null };

	// sentences that address a pointer or keyboard: they make no sense on paper
	const INTERACTIVE = /^(Drag|Press|Use the|Arrow|Shift|Click|Tap|Hover|Escape)\b/;
	function stripInteraction(root) {
		const blocks = root.querySelectorAll('.pe-sheet p, .pe-sheet .cap, .pe-sheet figcaption p');
		for (const el of blocks) {
			if (el.closest('.plate, pre, .pe-keep')) continue;
			if (el.children.length && el.querySelector('*:not(i):not(em):not(span):not(sup):not(sub):not(b):not(br)')) continue;
			const html = el.innerHTML;
			// split into sentences at ". " / "; " boundaries followed by a capital, keeping markup
			const parts = html.split(/(?<=[.;])\s+(?=[A-Z])/);
			// a closing clause that sends the reader to a control (": press <em>slanted eigenvectors</em> below.")
			// is cut at its colon; the sentence before it stands on its own
			const kept = parts.filter((s) => !INTERACTIVE.test(s.replace(/<[^>]+>/g, '').trim()))
				.map((s) => s.replace(/:\s+(?:press|drag|tap|click|hover)\b[^.;]*\.(?=(?:\s|<!--[^>]*-->)*$)/i, '.'));
			if (kept.length === parts.length && kept.every((s, i) => s === parts[i])) continue;
			if (!kept.length) el.remove();
			else el.innerHTML = kept.join(' ');
		}
	}

	// Blocks drawn for a 1440 px screen that are wider than the text block are scaled to fit it
	// (CSS zoom, so the layout follows); then every label inside a figure is brought up to the type
	// floor at the size the figure prints: a figure scaled down to its column gets larger labels,
	// up to twice its own, rather than unreadable ones. Both are reported.
	const LABEL_PX = 7 / 0.75; // labels print at 7 pt at least, where the figure allows
	function fit(root) {
		const block = root.getBoundingClientRect().width;
		for (const el of root.querySelectorAll('.pe-sheet .sheet > :not(.foot)')) {
			const w = el.scrollWidth;
			if (w > block + 1 && el.getBoundingClientRect().width <= block + 1) {
				const z = block / w;
				el.style.zoom = String(z);
				diag.notes.push(`scaled to fit: ${el.className} × ${z.toFixed(2)}`);
			}
		}
	}

	// after pagination, when every figure (print-only ones too) has its printed width
	function labelFloor(root) {
		for (const svg of root.querySelectorAll('.pagedjs_page svg')) {
			const vb = svg.viewBox.baseVal;
			const w = svg.getBoundingClientRect().width;
			if (!vb || !vb.width || !w) continue;
			const k = w / vb.width; // the drawn width already includes any zoom
			for (const t of svg.querySelectorAll('text')) {
				const px = parseFloat(getComputedStyle(t).fontSize);
				// a label with a raised index needs room for the index (80 %) to stay at 6.5 pt
				const tss = [...t.querySelectorAll('tspan')].filter((x) => x.textContent.trim());
				const ratio = Math.min(1, ...tss.map((x) => parseFloat(getComputedStyle(x).fontSize) / px));
				const floor = ratio < 1 ? MIN_PX / ratio + 0.2 : LABEL_PX;
				if (px * k >= floor) continue;
				const want = Math.min(floor / k, px * 3.2);
				t.style.fontSize = `${want.toFixed(2)}px`;
			}
		}
	}

	// A label raised to the type floor can grow into the registration cross that ends its row (sheet
	// 2's defects). It is moved left, clear of the cross, never onto another mark of its figure.
	function clearCrosses(root) {
		for (const svg of root.querySelectorAll('.pagedjs_page svg')) {
			const crosses = [...svg.querySelectorAll('g.regcross')].map((g) => g.getBoundingClientRect());
			if (!crosses.length) continue;
			const vb = svg.viewBox.baseVal;
			const k = vb && vb.width ? svg.getBoundingClientRect().width / vb.width : 1;
			const marks = [...svg.querySelectorAll('line, path, circle, rect')].filter((m) => !m.closest('g.regcross, text'));
			// the shift each clashing label needs; a column of labels (same x) moves together, so it stays flush
			const need = new Map(), clash = new Set();
			const texts = [...svg.querySelectorAll('text')];
			for (const t of texts) {
				const r = t.getBoundingClientRect();
				const c = crosses.find((q) => q.top < r.bottom && q.bottom > r.top && q.left < r.right + 2 && q.right > r.left);
				if (!c) continue;
				clash.add(t);
				const x = t.getAttribute('x');
				need.set(x, Math.max(need.get(x) ?? 0, r.right + 2.5 - c.left));
			}
			const blockedBy = (t, d) => {
				const r = t.getBoundingClientRect(), nl = r.left - d;
				return marks.some((m) => { const b = m.getBoundingClientRect(); return b.width < 400 && b.top < r.bottom && b.bottom > r.top && b.right > nl - 1.5 && b.left < r.left; });
			};
			for (const [x, d] of need) {
				const col = texts.filter((t) => t.getAttribute('x') === x);
				const stuck = col.find((t) => clash.has(t) && blockedBy(t, d));
				if (stuck) { diag.warnings.push(`p. ${svg.closest('.pagedjs_page')?.dataset.pageNumber}: label “${stuck.textContent}” touches a registration cross and has no room to move`); continue; }
				// the rest of the column follows, where it has room (a label that clears its cross anyway may stay)
				for (const t of col) if (clash.has(t) || !blockedBy(t, d)) t.setAttribute('transform', `translate(${(-d / k).toFixed(2)} 0)`);
			}
		}
	}

	// Superscript characters that none of the edition's faces has (⁻ ᵀ ᵏ) would print in a system
	// fallback font. A run of superscript characters containing one is set instead as a raised,
	// smaller run of the ordinary characters (− T k and the digits), in the edition's own faces.
	const SUP = { '⁰': '0', '¹': '1', '²': '2', '³': '3', '⁴': '4', '⁵': '5', '⁶': '6', '⁷': '7', '⁸': '8', '⁹': '9', '⁻': '−', 'ᵀ': 'T', 'ᵏ': 'k', '⁺': '+' };
	const RUN = /[⁰¹²³⁴⁵⁶⁷⁸⁹⁻ᵀᵏ⁺]+/g;
	const SUB = { '₀': '0', '₁': '1', '₂': '2', '₃': '3', '₄': '4', '₅': '5', '₆': '6', '₇': '7', '₈': '8', '₉': '9', 'ₐ': 'a', 'ₑ': 'e', 'ₒ': 'o', 'ₓ': 'x', 'ₖ': 'k', 'ₗ': 'l', 'ₘ': 'm', 'ₙ': 'n', 'ₚ': 'p', 'ₛ': 's', 'ₜ': 't' };
	const SUBRUN = /[₀-₉ₐₑₒₓₖₗₘₙₚₛₜ]+/g;
	const SUBMISSING = /[ₐₑₒₓₖₗₘₙₚₛₜ]/;
	function subscripts(root) {
		const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
		const hits = [];
		for (let t = walker.nextNode(); t; t = walker.nextNode()) if (SUBMISSING.test(t.textContent) && !t.parentElement.closest('svg')) hits.push(t);
		for (const t of hits) {
			const s = t.textContent;
			const frag = document.createDocumentFragment();
			let last = 0;
			for (const m of s.matchAll(SUBRUN)) {
				if (!SUBMISSING.test(m[0])) continue;
				frag.append(s.slice(last, m.index));
				const sub = document.createElement('sub');
				sub.className = 'pe-inf';
				sub.textContent = [...m[0]].map((c) => SUB[c]).join('');
				frag.append(sub);
				last = m.index + m[0].length;
			}
			frag.append(s.slice(last));
			t.replaceWith(frag);
		}
	}
	function superscripts(root) {
		const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
		const hits = [];
		for (let t = walker.nextNode(); t; t = walker.nextNode()) if (/[⁻ᵀᵏ⁺]/.test(t.textContent)) hits.push(t);
		for (const t of hits) {
			const inSvg = !!t.parentElement.closest('svg');
			const s = t.textContent;
			const frag = document.createDocumentFragment();
			let last = 0;
			for (const m of s.matchAll(RUN)) {
				if (!/[⁻ᵀᵏ⁺]/.test(m[0])) continue;
				frag.append(s.slice(last, m.index));
				const plain = [...m[0]].map((c) => SUP[c]).join('');
				if (inSvg) {
					const ts = document.createElementNS('http://www.w3.org/2000/svg', 'tspan');
					ts.setAttribute('dy', '-0.38em');
					ts.setAttribute('font-size', '80%');
					ts.textContent = plain;
					const back = document.createElementNS('http://www.w3.org/2000/svg', 'tspan');
					back.setAttribute('dy', '0.38em');
					back.textContent = ' ';
					frag.append(ts, back);
				} else {
					const sup = document.createElement('sup');
					sup.className = 'pe-sup';
					sup.textContent = plain;
					frag.append(sup);
				}
				last = m.index + m[0].length;
			}
			frag.append(s.slice(last));
			t.replaceWith(frag);
		}
	}

	// The characters that only the mono face has (print.css sends them to Noto Sans Mono) sit in
	// monospace cells, a fifth of an em of air either side. Each run is drawn in, without changing a
	// character, so the text reads and copies out as written.
	const MONO = /[⁻⁺⁼⁽⁾ⁿⁱᵀᵏₐₑₒₓₕₖₗₘₙₚₛₜ]+/g;
	function tightenMono(root) {
		const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
		const hits = [];
		for (let t = walker.nextNode(); t; t = walker.nextNode()) {
			MONO.lastIndex = 0;
			if (MONO.test(t.textContent) && !t.parentElement.closest('pre, code, .pe-nm')) hits.push(t);
		}
		for (const t of hits) {
			const inSvg = !!t.parentElement.closest('svg');
			const s = t.textContent;
			const frag = document.createDocumentFragment();
			let last = 0;
			for (const m of s.matchAll(MONO)) {
				frag.append(s.slice(last, m.index));
				const el = inSvg ? document.createElementNS('http://www.w3.org/2000/svg', 'tspan') : document.createElement('span');
				el.setAttribute('class', 'pe-nm');
				if (inSvg) el.setAttribute('dx', '-0.1em');
				el.textContent = m[0];
				frag.append(el);
				last = m.index + m[0].length;
			}
			frag.append(s.slice(last));
			t.replaceWith(frag);
		}
	}

	// Unicode superscript figures are drawn at about 60 % of the text; the exponent is the number that
	// matters (10⁻¹¹⁰⁸), so each run is set larger (print.css .pe-sx), its characters unchanged.
	const SUPS = /[⁰¹²³⁴⁵⁶⁷⁸⁹⁻⁺⁼⁽⁾ⁿⁱᵀᵏ]+/g;
	function enlargeSups(root) {
		const walker = document.createTreeWalker(root, NodeFilter.SHOW_TEXT);
		const hits = [];
		for (let t = walker.nextNode(); t; t = walker.nextNode()) {
			SUPS.lastIndex = 0;
			if (SUPS.test(t.textContent) && !t.parentElement.closest('pre, code, .pe-sx')) hits.push(t);
		}
		for (const t of hits) {
			const inSvg = !!t.parentElement.closest('svg');
			const s = t.textContent;
			const frag = document.createDocumentFragment();
			let last = 0;
			for (const m of s.matchAll(SUPS)) {
				frag.append(s.slice(last, m.index));
				const el = inSvg ? document.createElementNS('http://www.w3.org/2000/svg', 'tspan') : document.createElement('span');
				el.setAttribute('class', 'pe-sx');
				el.textContent = m[0];
				frag.append(el);
				last = m.index + m[0].length;
			}
			frag.append(s.slice(last));
			t.replaceWith(frag);
		}
	}

	function prepare(root) {
		enlargeSups(root);
		tightenMono(root);
		// superscripts(root) and subscripts(root) are no longer run: print.css gives the characters that
		// the text faces lack a face of the edition (Noto Sans Mono), so they print, and copy out, as
		// themselves. They stay here for a face that might need them.
		stripInteraction(root);
		// print-only figures declare where they go: data-pe-place="s<n>-<what>"
		for (const el of root.querySelectorAll('[data-pe-place]')) {
			const [, n, what] = el.dataset.pePlace.match(/^s(\d+)-(.*)$/) ?? [];
			const sheet = root.querySelector(`.pe-s${n} .sheet`);
			if (!sheet) continue;
			if (what === 'ball') {
				// the 3D still takes the place of the sheet's live ball (a canvas that cannot print)
				const live = sheet.querySelector(':scope > .fig.true');
				if (live) live.replaceWith(el);
				else sheet.querySelector(':scope > .text')?.after(el);
			}
		}
		// sheet 6's plate of statements (the setting, the theorems and the lower bound, verbatim)
		// is set by Statements.svelte as two spreads of their own, right after sheet 6
		const plate6 = root.querySelector('.pe-s6 .sheet .plate');
		if (plate6) {
			// in its place, a pointer to the statements pages
			const back = document.createElement('p');
			back.className = 'pe-back6';
			back.innerHTML = `<a href="#results">${plate6.querySelector('#plate-title')?.textContent ?? ''}</a>`;
			plate6.replaceWith(back);
		}
		// sheets 1 and 3: a half page of text, a plate, a half page of text would leave two pages half
		// empty; the text goes with the opener and the plate (the ball, the four overprints) follows
		for (const [n, plate] of [[1, '[data-pe-place="s1-ball"]'], [3, '.multiples']]) {
			const sh = root.querySelector(`.pe-s${n} .sheet`);
			const prose = sh?.querySelector(':scope > .prose'), fig = sh?.querySelector(`:scope > ${plate}`);
			if (prose && fig && fig.compareDocumentPosition(prose) & Node.DOCUMENT_POSITION_FOLLOWING) fig.before(prose);
		}
		// the key to the inks (the colour bar) goes where its inks first appear: after the sheet's
		// first figure, not at the sheet's end
		// sheet 4: the prose stays on the opener; the Jordan plate, its caption and its key make one page
		const s4 = root.querySelector('.pe-s4 .sheet');
		const s4plate = s4?.querySelector(':scope > .plate'), s4prose = s4?.querySelector(':scope > .prose');
		if (s4plate && s4prose) s4plate.before(s4prose);
		for (const sh of root.querySelectorAll('.pe-sheet .sheet')) {
			const key = sh.querySelector(':scope > .foot .colourbar, :scope > .foot .key8');
			if (key && sh === s4 && sh.querySelector(':scope > .caption')) { key.classList.add('pe-key'); sh.querySelector(':scope > .caption').after(key); continue; }
			if (!key) continue;
			const first = [...sh.children].find((c) => !c.matches('.head, .text, .read, .reg, .foot') && c.querySelector('svg, img') && getComputedStyle(c).display !== 'none');
			if (first) { key.classList.add('pe-key'); first.after(key); }
		}
		fit(root);
		// per sheet: the registration cross (as the sheet prints it) and the header words
		const sheets = {};
		for (const w of root.querySelectorAll('.pe-sheet')) {
			const n = w.dataset.sheet;
			const reg = w.querySelector('.reg.tl svg') ?? w.querySelector('.reg svg');
			const head = w.querySelectorAll('.sheethead span');
			// the sheet's one label for its crosses, with the screen's scale (1 = 140 px) restated on paper
			const note = ((w.querySelector('.reg-note .long') ?? w.querySelector('.reg-note'))?.textContent ?? '').trim()
				.replace(/\(1 = (\d+(?:\.\d+)?) px\)/, (_, px) => `(1 = ${Math.round((Number(px) * 25.4) / 96)} mm)`);
			const off = Number(note.match(/=\s*(\d+\.\d+)\b/)?.[1] ?? 0);
			sheets[n] = {
				reg: reg ? reg.outerHTML : '',
				note, noteOff: Number.isFinite(off) ? off : 0,
				name: head[0]?.textContent ?? '',
				of: head[1]?.textContent ?? '',
				title: w.dataset.title
			};
		}
		const zero = root.querySelector('.pe-reg-zero svg');
		const slug = root.querySelector('.pe-slugsrc .slug')?.textContent.trim() ?? '';
		return { sheets, zero: zero ? zero.outerHTML : '', slug };
	}

	function furniture(info) {
		return class extends window.Paged.Handler {
			constructor(chunker, polisher, caller) { super(chunker, polisher, caller); }
			afterPageLayout(pageEl, page) {
				const area = pageEl.querySelector('.pagedjs_area');
				const sheetEl = area.querySelector('[data-sheet]');
				const kind = area.querySelector('[data-pe-page]')?.dataset.pePage ?? (sheetEl ? 'sheet' : 'blank');
				const left = pageEl.classList.contains('pagedjs_left_page');
				pageEl.dataset.peKind = kind;
				if (kind === 'cover' && !area.querySelector('.pe-cover')) return;
				const box = pageEl.querySelector('.pagedjs_sheet') ?? pageEl;
				const f = document.createElement('div');
				f.className = 'pe-furniture';
				const W = 189 * PX_PER_MM, H = 246 * PX_PER_MM;
				const s = sheetEl ? info.sheets[sheetEl.dataset.sheet] : null;
				const reg = s?.reg || area.querySelector('[data-pe-reg]')?.innerHTML || info.zero;
				const at = 9 * PX_PER_MM;
				for (const [x, y] of [[at, at], [W - at, at], [at, H - at], [W - at, H - at]]) {
					const r = document.createElement('div');
					r.className = 'pe-reg';
					r.style.left = `${x}px`;
					r.style.top = `${y}px`;
					r.innerHTML = reg;
					f.appendChild(r);
				}
				const inner = (left ? 19 : 19) * PX_PER_MM;
				const outer = 15 * PX_PER_MM;
				const L = left ? outer : inner, R = left ? inner : outer;
				if (kind === 'cover') {
					const sl = document.createElement('div');
					sl.className = 'pe-slug';
					// on a paper ground, so a cover that runs to the foot keeps its slug legible
					const t = document.createElement('span');
					t.textContent = info.slug;
					t.style.cssText = 'background:var(--paper);padding:.6mm 2mm';
					sl.appendChild(t);
					sl.style.left = '0'; sl.style.right = '0'; sl.style.bottom = '9mm'; sl.style.textAlign = 'center';
					f.appendChild(sl);
					box.style.position = 'relative';
					box.appendChild(f);
					return;
				}
				if (kind === 'sheet' && s?.note) {
					// beside the top-left pair, in the band above the running head: what the offset is
					const nt = document.createElement('div');
					nt.className = 'pe-regnote';
					nt.textContent = s.note;
					nt.style.left = `${(9 + 5.8 + 2) * PX_PER_MM + s.noteOff * REG_PX}px`;
					f.appendChild(nt);
				}
				if (kind === 'sheet' || kind === 'appendix' || kind === 'results') {
					const h = document.createElement('div');
					h.className = 'pe-runhead';
					h.style.left = `${L}px`;
					h.style.right = `${R}px`;
					const a = kind === 'sheet' ? s.name : (area.querySelector('[data-pe-head]')?.dataset.peHead ?? '');
					const b = kind === 'sheet' ? `${s.title} · ${s.of}` : '';
					h.innerHTML = left ? `<span>${a}</span><span>${b}</span>` : `<span>${b}</span><span>${a}</span>`;
					f.appendChild(h);
				}
				const fo = document.createElement('div');
				fo.className = 'pe-folio';
				fo.textContent = String(page.position + 1);
				fo.style[left ? 'left' : 'right'] = `${left ? L : R}px`;
				f.appendChild(fo);
				const sl = document.createElement('div');
				sl.className = 'pe-slug';
				sl.textContent = info.slug;
				sl.style[left ? 'right' : 'left'] = `${left ? R : L}px`;
				f.appendChild(sl);
				box.style.position = 'relative';
				box.appendChild(f);
			}
		};
	}

	function audit() {
		const pages = [...document.querySelectorAll('.pagedjs_page')];
		let min = Infinity, minAt = '';
		const small = new Map();
		const note = (px, what, p) => {
			if (px < min) { min = px; minAt = `${what} (p. ${p})`; }
			if (px < MIN_PX - 0.05) small.set(`${what}`, `${(px * 0.75).toFixed(2)} pt on p. ${p}`);
		};
		for (const pg of pages) {
			const p = +pg.dataset.pageNumber;
			const content = pg.querySelector('.pagedjs_page_content');
			const cb = content.getBoundingClientRect();
			// type sizes: HTML text and SVG text (scaled by the figure)
			const walker = document.createTreeWalker(pg, NodeFilter.SHOW_TEXT);
			const seen = new Set();
			for (let t = walker.nextNode(); t; t = walker.nextNode()) {
				if (!t.textContent.trim()) continue;
				const el = t.parentElement;
				if (seen.has(el) || el.closest('.pe-allow-small')) continue;
				seen.add(el);
				const cs = getComputedStyle(el);
				if (cs.display === 'none' || cs.visibility === 'hidden') continue;
				let px = parseFloat(cs.fontSize);
				for (let a = el; a && a !== pg; a = a.parentElement) { const z = parseFloat(a.style?.zoom); if (z) px *= z; }
				const svg = el.closest('svg');
				if (svg) {
					const vb = svg.viewBox.baseVal;
					const w = svg.getBoundingClientRect().width;
					// the rect already includes any zoom: undo the zoom applied above, use the drawn scale
					let zz = 1;
					for (let a = el; a && a !== pg; a = a.parentElement) { const z = parseFloat(a.style?.zoom); if (z) zz *= z; }
					if (vb && vb.width && w) px = (px / zz) * (w / vb.width);
				}
				const rect = el.getBoundingClientRect();
				if (rect.width === 0 && rect.height === 0) continue;
				note(px, `${el.tagName.toLowerCase()}.${[...el.classList].join('.')} “${t.textContent.trim().slice(0, 40)}”`, p);
			}
			// content that runs off the text block
			if (pg.dataset.peKind !== "cover") for (const el of content.querySelectorAll("figure, svg, p, pre, table, img")) {
				const r = el.getBoundingClientRect();
				if (!r.height) continue;
				if (r.bottom > cb.bottom + 2) diag.warnings.push(`p. ${p}: ${el.tagName.toLowerCase()}.${el.className?.baseVal ?? el.className} runs ${(r.bottom - cb.bottom).toFixed(0)} px below the text block`);
			}
			// figures split across pages
			for (const el of content.querySelectorAll('figure[data-split-to], .fig[data-split-to], .st[data-split-to], svg[data-split-to]')) {
				diag.warnings.push(`p. ${p}: a figure (${el.className?.baseVal ?? el.className}) is split across the page turn`);
			}
		}
		for (const [w, v] of small) diag.warnings.push(`type below 6.5 pt: ${w}: ${v}`);
		diag.minType = { pt: +(min * 0.75).toFixed(2), at: minAt };
	}

	function outline() {
		const out = [];
		for (const el of document.querySelectorAll('[data-pe-outline]')) {
			if (el.dataset.splitFrom) continue;
			const pg = el.closest('.pagedjs_page');
			const r = el.getBoundingClientRect(), pr = pg.getBoundingClientRect();
			out.push({ title: el.dataset.peOutline, page: +pg.dataset.pageNumber - 1, y: r.top - pr.top });
		}
		return out;
	}

	window.__pePaginate = async () => {
		const t0 = performance.now();
		try {
			const root = document.querySelector('.pe');
			if (!root) return { error: 'no .pe root on /print/' };
			// Paged.js keeps only @media print; modern range syntax is rewritten so it can parse it
			const ranges = (css) => css.replace(/\(\s*(width|height)\s*(<=|>=|<|>)\s*([^)]+?)\s*\)/g, (_, dim, op, v) => `(${op[0] === '<' ? 'max' : 'min'}-${dim}:${v})`);
			const sheets = [];
			for (const el of document.querySelectorAll('link[rel="stylesheet"], style')) {
				if (el.tagName === 'LINK') sheets.push({ [el.href]: ranges(await (await fetch(el.href)).text()) });
				else if (el.textContent.trim()) sheets.push({ [`${location.href}#style-${sheets.length}`]: ranges(el.textContent) });
			}
			const info = prepare(root);
			const meta = { ...root.dataset };
			const html = root.outerHTML;
			document.querySelectorAll('link[rel="stylesheet"], style, script').forEach((el) => el.remove());
			document.body.innerHTML = '';
			document.documentElement.classList.add('pe-paged');
			const holder = document.createElement('div');
			document.body.appendChild(holder);
			window.Paged.registerHandlers(furniture(info));
			const previewer = new window.Paged.Previewer();
			// Paged.js gives continued blocks a ::first-letter rule; it splits ligatures in the text layer
			const setup = previewer.polisher.setup.bind(previewer.polisher);
			previewer.polisher.setup = () => {
				const sheet = setup();
				for (const st of document.querySelectorAll('style[data-pagedjs-inserted-styles]')) {
					const rules = st.sheet?.cssRules ?? [];
					for (let i = rules.length - 1; i >= 0; i--) if (rules[i].selectorText?.includes('::first-letter')) st.sheet.deleteRule(i);
				}
				return sheet;
			};
			const flow = await previewer.preview(html, sheets, holder);
			await document.fonts.ready;
			await Promise.all([...document.querySelectorAll('img')].map((img) => (img.complete ? null : new Promise((r) => { img.onload = img.onerror = r; }))));
			labelFloor(document);
			clearCrosses(document);
			audit();
			return {
				pages: flow.total,
				ms: performance.now() - t0,
				trim: { w: +meta.trimW, h: +meta.trimH },
				meta: { title: meta.title, subtitle: meta.subtitle },
				outline: outline(),
				kinds: [...document.querySelectorAll('.pagedjs_page')].map((p) => p.dataset.peKind ?? ''),
				diagnostics: diag
			};
		} catch (e) {
			return { error: `${e.message}\n${(e.stack || '').split('\n').slice(0, 6).join('\n')}` };
		}
	};
})();
