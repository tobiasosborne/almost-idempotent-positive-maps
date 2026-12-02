<script lang="ts" module>
	export type Study = 'decls' | 'holes' | 'map';
</script>

<script lang="ts">
	/**
	 * print: the cover, in one of three studies, each made of real data from the development.
	 *
	 *  decls  every theorem and lemma name of the Lean development (2,377), in file order, as type;
	 *         the eight theorems of Main.lean on green.
	 *  holes  the Lean development as a perforated green form: one paper hole for every 20 non-blank
	 *         lines of each file, files one after another, each top-level folder starting a new row.
	 *  map    the lemma graph (the proof map of sheet 8, tall form): 56 lemmas, the 8 Lean theorems.
	 *
	 * Common to all three: the title at a modest size, the placeholder for the author, the slug line,
	 * and the registration crosses printed twice, the second impression offset by the η of the worked
	 * example (0.0564), the first thing the book shows.
	 */
	import cover from '../../../../print/data/cover.json';
	import { front } from '#lib/content.ts';
	import { REG_SCALE, regCrossFigure, toSvg, press, WORKED_DELTA } from '../../../../core/index.ts';
	import { proofMapFigure } from '../../../../core/section8.ts';
	import { wordsTall } from '../s8.ts';
	import slug from '../slug.json';

	let { study = 'holes' as Study, label = '' }: { study?: Study; label?: string } = $props();

	const W = 189, H = 246; // mm
	const MM = 96 / 25.4; // px per mm
	const eta = press(WORKED_DELTA).eta;
	/** offset of the second impression on each axis, in mm (η × reg-scale px on the diagonal) */
	const off = ((eta * REG_SCALE) / Math.SQRT2) / MM;
	const cross = toSvg(regCrossFigure(eta), { decorative: true });
	const MONTHS = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
	const [y, m, d] = slug.checked.split('-').map(Number);
	const slugLine = `${slug.branch} ${slug.commit} · ${slug.axioms.join(', ')} · ${d} ${MONTHS[m - 1]} ${y}`;
	const author = '{author}';

	// ── holes ───────────────────────────────────────────────────────────────────────
	const PER = 20; // non-blank lines per hole
	const pitch = 2.45, hr = 0.7; // mm
	const fx0 = 13, fx1 = W - 13, fy0 = 56, fy1 = H - 21;
	const cols = Math.floor((fx1 - fx0) / pitch);
	type Hole = [number, number];
	const holes: Hole[] = [];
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

	// ── decls ───────────────────────────────────────────────────────────────────────
	const MAIN = new Set(cover.files.find((f) => f.file === 'Main.lean')?.decls ?? []);

	// ── map ─────────────────────────────────────────────────────────────────────────
	const map = proofMapFigure({ selected: null }, 1, wordsTall, 'tall');
</script>

<section class="pe-cover pe-cover-{study}" data-pe-page="cover" data-pe-outline={label || null}>
	{#if study === 'holes'}
		<svg class="pe-cover-art" viewBox="0 0 {W} {H}" aria-hidden="true">
			<path d="M{fx0} {fy0}h{fx1 - fx0}v{fieldH}h{-(fx1 - fx0)}Z{holePath}" fill-rule="evenodd" style="fill:var(--green);fill-opacity:.9;mix-blend-mode:multiply" />
		</svg>
	{:else if study === 'decls'}
		<div class="pe-cover-names" aria-hidden="true">
			{#each cover.files as f (f.file)}{#each f.decls as n}{#if f.file === 'Main.lean' && MAIN.has(n)}<b>{n}</b>{:else}<span>{n}</span>{/if} {/each}{/each}
		</div>
	{:else}
		<div class="pe-cover-map" aria-hidden="true">{@html toSvg(map, { decorative: true })}</div>
	{/if}

	<div class="pe-cover-title" style="--off:{off}mm">
		<h1>{front.title}</h1>
		{#each front.prose['Subtitle'] ?? [] as p}<p class="sub">{@html p}</p>{/each}
		<p class="author">{author}</p>
	</div>

	<!-- the crosses and the slug: page furniture in the book (paginate.js), drawn here for the studies -->
	<div data-pe-reg hidden>{@html cross}</div>
	<div class="pe-cover-furniture">
		{#each [[9, 9], [W - 9, 9], [9, H - 9], [W - 9, H - 9]] as [x, yy]}
			<div class="pe-reg" style="left:{x}mm;top:{yy}mm">{@html cross}</div>
		{/each}
		<p class="pe-cover-slug">{slugLine}</p>
	</div>
</section>
