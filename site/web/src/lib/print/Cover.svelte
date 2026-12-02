<script lang="ts" module>
	export type Study = 'decls' | 'holes' | 'map' | 'ball' | 'twice';
</script>

<script lang="ts">
	/**
	 * print: the cover, in one of five studies, each made of real data.
	 *
	 *  decls  every theorem and lemma name of the Lean development (2,377) as type.
	 *  holes  the Lean development as a perforated green form, one hole per 20 non-blank lines.
	 *  map    the lemma graph (the proof map of sheet 8, tall form).
	 *  ball   the ball of sheet 1 at the worked example (δ = 0.06), a 3D still of the surface dots
	 *         (cyan; pink: the same dots after Φ twice), large and bleeding off the page.
	 *  twice  the family of sheet 1 as a press ramp: one row per map Φ = diag(1, 1, δ) on Bloch
	 *         vectors, δ from 0 to 1; ink, how far Φ leaves the ball's height (δ); pink, Φ applied
	 *         twice (δ²), printed just below it. The pink falls short by η = δ − δ², at 1 = 150 mm.
	 *
	 * In `ball` and `twice` the title is printed twice, the pink impression off by the η of the worked
	 * example at the page's registration scale (1 = 140 px = 37 mm), as the crosses are.
	 */
	import { onMount } from 'svelte';
	import cover from '../../../../print/data/cover.json';
	import { front } from '#lib/content.ts';
	import { REG_SCALE, regCrossFigure, regLabel, toSvg, press, WORKED_DELTA } from '../../../../core/index.ts';
	import { proofMapFigure } from '../../../../core/section8.ts';
	import { wordsTall } from '../s8.ts';
	import { label as l1 } from '../s1.ts';
	import PrintBall from './PrintBall.svelte';
	import slug from '../slug.json';

	let { study = 'holes' as Study, label = '', done = $bindable(true), back = false }: { study?: Study; label?: string; done?: boolean; back?: boolean } = $props();
	const n = (x: number) => x.toLocaleString('en-GB');
	// the ball is a WebGL still: the page waits for it
	if (study === 'ball' && !back) done = false;

	const W = 189, H = 246; // mm
	const MM = 96 / 25.4; // px per mm
	const worked = press(WORKED_DELTA);
	const eta = worked.eta;
	/** the pink impression's offset, in mm: η × the page's registration scale, to the right */
	const off = (eta * REG_SCALE) / MM;
	const cross = toSvg(regCrossFigure(eta, { dir: [1, 0] }), { decorative: true });
	const regNote = regLabel(eta).replace(/\(1 = (\d+) px\)/, (_, px: string) => `(1 = ${Math.round((Number(px) * 25.4) / 96)} mm)`);
	const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
	const [y, m, d] = slug.checked.split('-').map(Number);
	const slugLine = `built from ${slug.commit} · Lean check recorded ${d} ${MONTHS[m - 1]} ${y}, ${slug.checkedAt} · ${slug.axioms.join(', ')}`;
	/** the author: the `## Author` block of site/content/00-front.md; none is printed while it is absent */
	const author = front.prose['Author'] ?? [];
	const twiceTitle = study === 'ball' || study === 'twice';

	// The second impression of the title is an image of the first, not a second title, so the title
	// is read out of the PDF once (critique 2, B11). Each letter is drawn where the layout put it in
	// the first impression, in pink on white at 1200 dpi, and printed with multiply: white leaves the
	// paper as it is, so the image has no edge and needs no transparency.
	let h1El: HTMLElement | undefined = $state();
	let imp2 = $state('');
	const DPI = 1200;
	onMount(() => {
		if (!twiceTitle || !h1El) return;
		const el = h1El;
		(window as unknown as { __peTitle?: Promise<void> }).__peTitle = (async () => {
			await document.fonts.ready;
			const box = el.getBoundingClientRect();
			const cs = getComputedStyle(el);
			const tn = [...el.childNodes].find((n) => n.nodeType === Node.TEXT_NODE && n.textContent?.trim()) as Text | undefined;
			if (!tn) return;
			const pad = 2; // CSS px of white around the letters, for their overhang
			const k = DPI / 96, w = box.width + 2 * pad, h = box.height + 2 * pad;
			const cv = document.createElement('canvas');
			cv.width = Math.ceil(w * k); cv.height = Math.ceil(h * k);
			const ctx = cv.getContext('2d')!;
			ctx.fillStyle = '#fff';
			ctx.fillRect(0, 0, cv.width, cv.height);
			ctx.scale(k, k);
			ctx.font = `${cs.fontWeight} ${cs.fontSize} ${cs.fontFamily}`;
			ctx.fillStyle = getComputedStyle(document.documentElement).getPropertyValue('--pink').trim() || '#e8457a';
			const asc = ctx.measureText('H').fontBoundingBoxAscent;
			const t = tn.textContent ?? '', r = document.createRange();
			for (let i = 0; i < t.length; i++) {
				if (!t[i].trim()) continue;
				r.setStart(tn, i); r.setEnd(tn, i + 1);
				const q = r.getClientRects()[0];
				if (!q) continue;
				ctx.fillText(cs.textTransform === 'uppercase' ? t[i].toUpperCase() : t[i], q.left - box.left + pad, q.top - box.top + asc + pad);
			}
			imp2 = `<img class="imp2" alt="" aria-hidden="true" src="${cv.toDataURL('image/png')}" style="width:${w}px;height:${h}px;margin:${-pad}px 0 0 ${-pad}px">`;
		})();
	});

	// ── holes ───────────────────────────────────────────────────────────────────────
	const PER = 20; // non-blank lines per hole
	const pitch = 2.45, hr = 0.7; // mm
	const fx0 = 13, fx1 = W - 13, fy0 = 56;
	const cols = Math.floor((fx1 - fx0) / pitch);
	const holes: [number, number][] = [];
	let rowsUsed = 0;
	{
		let c = 0, r = 0, dir = '';
		for (const f of cover.files) {
			const top = f.file.includes('/') ? f.file.split('/')[0] : '';
			if (dir && top !== dir && c > 0) { r++; c = 0; }
			dir = top;
			const n = Math.ceil(f.nonBlank / PER);
			for (let k = 0; k < n; k++) {
				holes.push([fx0 + pitch * (c + 0.5), fy0 + pitch * (r + 0.5)]);
				if (++c >= cols) { c = 0; r++; }
			}
			if (c > 0 && ++c >= cols) { c = 0; r++; } // one unpunched place between files
		}
		rowsUsed = r + (c > 0 ? 1 : 0);
	}
	const fieldH = rowsUsed * pitch;
	const holePath = holes.map(([x, yy]) => `M${(x - hr).toFixed(2)} ${yy.toFixed(2)}a${hr} ${hr} 0 1 0 ${2 * hr} 0a${hr} ${hr} 0 1 0 ${-2 * hr} 0Z`).join('');

	// ── decls / map ─────────────────────────────────────────────────────────────────
	const MAIN = new Set(cover.files.find((f) => f.file === 'Main.lean')?.decls ?? []);
	const map = study === 'map' ? proofMapFigure({ selected: null }, 1, wordsTall, 'tall') : null;

	// ── twice: the family as a press ramp ───────────────────────────────────────────
	const RX = 21, RLEN = 150; // mm: the bar of δ = 1 is 150 mm long
	const RY0 = 76, RY1 = 214, ROWS = 56;
	const ramp = (() => {
		if (study !== 'twice') return [];
		const ds = Array.from({ length: ROWS + 1 }, (_, k) => k / ROWS);
		if (!ds.includes(WORKED_DELTA)) ds.push(WORKED_DELTA);
		ds.sort((a, b) => a - b);
		const pitchR = (RY1 - RY0) / (ds.length - 1);
		return ds.map((dl, i) => {
			const p = press(dl);
			return {
				y: RY0 + i * pitchR, h: pitchR * 0.36,
				once: p.T[2][2] * RLEN, twice: p.T2[2][2] * RLEN, eta: p.eta,
				inside: p.inside, exact: p.eta === 0, worked: dl === WORKED_DELTA
			};
		});
	})();
	const workedRow = ramp.find((r) => r.worked);
</script>

<section class="pe-cover pe-cover-{study}" class:pe-back={back} data-pe-page="cover" data-pe-outline={label || null}>
	{#if study === 'holes'}
		<svg class="pe-cover-art" viewBox="0 0 {W} {H}" aria-hidden="true">
			<path d="M{fx0} {fy0}h{fx1 - fx0}v{fieldH}h{-(fx1 - fx0)}Z{holePath}" fill-rule="evenodd" style="fill:var(--green);fill-opacity:.9;mix-blend-mode:multiply" />
		</svg>
	{:else if study === 'decls'}
		<div class="pe-cover-names pe-allow-small" aria-hidden="true">
			{#each cover.files as f (f.file)}{#each f.decls as n}{#if f.file === 'Main.lean' && MAIN.has(n)}<b>{n}</b>{:else}<span>{n}</span>{/if} {/each}{/each}
		</div>
	{:else if study === 'map' && map}
		<div class="pe-cover-mapart" aria-hidden="true">{@html toSvg(map, { decorative: true })}</div>
	{:else if study === 'ball'}
		<div class="pe-cover-sphere" aria-hidden="true"><PrintBall bare px={4600} place="cover" bind:done /></div>
	{:else if study === 'twice'}
		<svg class="pe-cover-art" viewBox="0 0 {W} {H}" aria-hidden="true">
			{#each ramp as r}
				{#if r.inside}<rect x={RX - 6} y={r.y - r.h} width="3.2" height={r.h * 2} style="fill:var(--yellow)" />{/if}
				{#if r.exact}
					<rect x={RX} y={r.y - r.h} width={Math.max(r.once, 0.6)} height={r.h * 2} style="fill:var(--green)" />
				{:else}
					<rect x={RX} y={r.y - r.h} width={r.once} height={r.h} style="fill:var(--ink)" />
					<rect x={RX} y={r.y} width={r.twice} height={r.h} style="fill:var(--pink)" />
				{/if}
			{/each}
			{#if workedRow}
				<path d="M{RX + workedRow.once + 2} {workedRow.y}h6" style="stroke:var(--ink);stroke-width:.2" />
				<text x={RX + workedRow.once + 9.5} y={workedRow.y + 1.1} class="pe-ramp-label">{l1('presetWorkedName')}: δ = {WORKED_DELTA}, η = {workedRow.eta.toFixed(4)}</text>
			{/if}
		</svg>
		<p class="pe-ramp-note">Each row is one map Φ = diag(1, 1, δ) on Bloch vectors, δ from 0 (top) to 1 (bottom), 1 = 150 mm. Ink: Φ once, δ. Pink, just below: Φ twice, δ². Yellow: η ≤ 1/16. Green: η = 0.</p>
	{/if}

	{#if back}
	<p class="pe-back-fact" class:on-names={study === 'decls'}>{#if study === 'decls'}The Lean development by name, every theorem and lemma in the order of the files, the eight theorems of Main.lean on green:{:else}The Lean development, one paper hole for every {PER} non-blank lines of each file:{/if} {n(cover.totals.files)} files, {n(cover.totals.nonBlank)} non-blank lines, {n(cover.totals.decls)} theorems and lemmas. The counting rules are in the colophon.</p>
	{:else}
	<div class="pe-cover-title" class:twice={twiceTitle} style="--off:{off}mm">
		<h1 bind:this={h1El}>{front.title}{#if twiceTitle}{@html imp2}{/if}</h1>
		{#each front.prose['Subtitle'] ?? [] as p}<p class="sub">{@html p}</p>{/each}
		{#each author as a}<p class="author">{@html a}</p>{/each}
	</div>
	{/if}

	<!-- the crosses and the slug: page furniture in the book (paginate.js), drawn here for the studies -->
	<div data-pe-reg hidden>{@html cross}</div>
	<p class="pe-cover-regnote">{regNote}</p>
	<div class="pe-cover-furniture">
		{#each [[9, 9], [W - 9, 9], [9, H - 9], [W - 9, H - 9]] as [x, yy]}
			<div class="pe-reg" style="left:{x}mm;top:{yy}mm">{@html cross}</div>
		{/each}
		<p class="pe-cover-slug">{slugLine}</p>
	</div>
</section>
