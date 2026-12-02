<script lang="ts">
	/**
	 * Proof sheet 6: "The three theorems, stated plainly". The ruler (η from 485 down to 10⁻¹¹⁰⁸, one
	 * hole per decade) and the statements plate. State: η, as m·10ᵉ. Hash key: s6.eta.
	 */
	import { toSvg, keyFor } from '../../../../core/index.ts';
	import { ETA_MAX_LOG, ETA_MIN_LOG, WORKED_ETA, logAt, parseSci, rulerFigure, rulerGeom, sciFromLog, sciLog, sciToString } from '../../../../core/section6.ts';
	import type { Sci } from '../../../../core/section6.ts';
	import { onMount } from 'svelte';
	import { clauses, fmtText, keyEntries, label, readoutLine, reading, rulerWords, sentences, text } from '../s6.ts';
	import { label as label1 } from '../s1.ts';
	import RegMarks from './RegMarks.svelte';
	import SheetHead from './SheetHead.svelte';
	import ColourBar from './ColourBar.svelte';
	import Slug from './Slug.svelte';

	let { n, N }: { n: number; N: number } = $props();

	let eta: Sci = $state(WORKED_ETA);
	const r = $derived(reading(eta));
	const wide = $derived(rulerFigure(eta, 100, 1, rulerWords));
	const narrow = $derived(rulerFigure(eta, 50, 1, rulerWords));
	const present = $derived(keyFor([wide]));
	const key = keyEntries();
	const presets: { name: string; eta: Sci }[] = [
		{ name: label('presetWorked'), eta: WORKED_ETA },
		{ name: label('presetBite'), eta: { m: 1, e: -4 } },
		{ name: label('presetThird'), eta: { m: 1, e: -1108 } }
	];
	const same = (a: Sci, b: Sci) => a.e === b.e && Math.abs(a.m - b.m) < 1e-9;

	/** Round to three figures, so the readouts and the URL show what the reader set. */
	function setLog(L: number) {
		const c = Math.min(ETA_MAX_LOG, Math.max(ETA_MIN_LOG, L));
		const s = sciFromLog(c);
		const m = Number(s.m.toPrecision(3));
		eta = m >= 10 ? { m: 1, e: s.e + 1 } : { m, e: s.e };
	}

	let dragging = false;
	function fromPointer(e: PointerEvent, per: 100 | 50) {
		const el = e.currentTarget as HTMLElement;
		const svg = el.querySelector('svg');
		if (!svg) return;
		const b = svg.getBoundingClientRect();
		const g = rulerGeom(per);
		const list = per === 100 ? wide : narrow;
		setLog(logAt(g, ((e.clientX - b.left) * g.width) / b.width, ((e.clientY - b.top) * list.height) / b.height));
	}
	function keydown(e: KeyboardEvent) {
		const L = sciLog(eta);
		const small = e.shiftKey ? 0.01 : 0.1;
		const steps: Record<string, number> = { ArrowLeft: small, ArrowUp: small, ArrowRight: -small, ArrowDown: -small, PageUp: 10, PageDown: -10 };
		if (e.key in steps) setLog(L + steps[e.key]);
		else if (e.key === 'Home') setLog(ETA_MAX_LOG);
		else if (e.key === 'End') setLog(ETA_MIN_LOG);
		else return;
		e.preventDefault();
	}

	let plateOpen = $state(true);
	onMount(() => {
		if (matchMedia('screen and (max-width: 980px)').matches) plateOpen = false;
		const open = () => (plateOpen = true);
		addEventListener('beforeprint', open);
		return () => removeEventListener('beforeprint', open);
	});
	onMount(() => {
		const h = new URLSearchParams(location.hash.slice(1));
		const s = parseSci(h.get('s6.eta') ?? '');
		if (s && sciLog(s) <= ETA_MAX_LOG + 1e-9 && sciLog(s) >= ETA_MIN_LOG - 1e-9) eta = s;
	});
	let mounted = false;
	onMount(() => (mounted = true));
	$effect(() => {
		const v = sciToString(eta);
		if (!mounted) return;
		const h = new URLSearchParams(location.hash.slice(1));
		h.delete('s6.eta');
		const rest = h.toString();
		history.replaceState(null, '', '#' + (rest ? rest + '&' : '') + 's6.eta=' + v);
	});
	const valuetext = $derived(`η = ${fmtText(eta)}`);
</script>

<section class="sheet s6" id="sheet-{n}" aria-label={text.heading}>
	<RegMarks eta={sciLog(eta) < -6 ? 0 : eta.m * 10 ** eta.e} value={sciLog(eta) < -6 ? fmtText(eta) : undefined} />
	<header class="head">
		<SheetHead name={label1('sheetName')} of={label1('sheetOf', { n: String(n), N: String(N) })} />
		<dl class="readout" aria-live="polite">
			{#each readoutLine(r) as it (it.name)}
				<div>
					<dt>{it.name}</dt>
					<dd class={it.tone}>{#if it.highlight}<span class="hl"></span>{/if}<span>{@html it.value}</span></dd>
				</div>
			{/each}
		</dl>
	</header>

	<div class="text">
		<h2 class="label">{n} · {text.heading}</h2>
		{#each text.lead as para}<p class="claim">{@html para}</p>{/each}
	</div>
	<div class="read" aria-live="polite">
		{#each sentences(r) as s}<p>{@html s}</p>{/each}
		<div class="presets">
			{#each presets as p (p.name)}
				<button type="button" aria-pressed={same(p.eta, eta)} onclick={() => (eta = p.eta)}>{p.name}</button>
			{/each}
		</div>
	</div>

	<figure class="fig ruler">
		<figcaption>
			<h3 class="label">{label('rulerTitle')}</h3>
			<p class="cap">{label('rulerHint')}</p>
		</figcaption>
		{#each [[100, wide], [50, narrow]] as const as [per, list] (per)}
			<div
				class="rul rul{per}"
				role="slider"
				tabindex="0"
				aria-label={label('rulerName')}
				aria-valuemin={ETA_MIN_LOG}
				aria-valuemax={ETA_MAX_LOG}
				aria-valuenow={sciLog(eta)}
				aria-valuetext={valuetext}
				onpointerdown={(e) => { dragging = true; (e.currentTarget as HTMLElement).setPointerCapture(e.pointerId); fromPointer(e, per); }}
				onpointermove={(e) => dragging && fromPointer(e, per)}
				onpointerup={() => (dragging = false)}
				onpointercancel={() => (dragging = false)}
				onkeydown={keydown}
			>
				{@html toSvg(list)}
			</div>
		{/each}
	</figure>

	<div class="states" aria-hidden="true">
		{#each presets as p (p.name)}
			<div><h4 class="label">{p.name}</h4>{#each sentences(reading(p.eta)) as s}<p>{@html s}</p>{/each}</div>
		{/each}
	</div>

	<div class="caption">
		{#each text.caption as para}<p>{@html para}</p>{/each}
	</div>

	<div class="prose">
		{#each text.body as para}<p>{@html para}</p>{/each}
	</div>

	<!-- open on a wide screen and in print; on a phone it is one press away -->
	<details class="plate" bind:open={plateOpen}>
		<summary class="plate-head">
			<h3 id="plate-title">{label('plateTitle')}</h3>
			<p>{label('plateNote')}</p>
		</summary>
		<div class="clauses">
			{#each clauses as c (c.head)}
				<div class="clause">
					<h4>{c.head}</h4>
					{#each c.parts as part}
						{#if part.kind === 'text'}
							<p>{@html part.html}</p>
						{:else}
							<div class="disp">{#each part.lines as l}<div>{@html l}</div>{/each}</div>
						{/if}
					{/each}
				</div>
			{/each}
		</div>
	</details>

	<footer class="foot">
		<ColourBar entries={key} {present} eta={eta.m * 10 ** eta.e} />
		<Slug />
	</footer>
</section>

<style>
	.s6 {
		display: grid;
		grid-template-columns: 340px minmax(0, 1fr);
		column-gap: var(--sp-6);
		grid-template-areas: 'head head' 'text read' 'ruler ruler' 'cap cap' 'prose prose' 'plate plate' 'foot foot';
		align-content: start;
	}
	.head { grid-area: head; }
	.text { grid-area: text; }
	.read { grid-area: read; padding-top: var(--sp-5); max-width: 80ch; }
	.read p { margin: 0 0 var(--sp-2); }
	.ruler { grid-area: ruler; }
	.caption { grid-area: cap; font-size: var(--fs-small); line-height: 1.45; max-width: 110ch; }
	.caption p { margin: var(--sp-3) 0 0; }
	.prose { grid-area: prose; columns: 2; column-gap: var(--sp-6); margin-top: var(--sp-5); border-top: var(--hair) solid var(--rule); padding-top: var(--sp-3); }
	.prose p { margin: 0 0 var(--sp-3); break-inside: avoid; }
	.foot { grid-area: foot; }
	.text h2 { margin: var(--sp-5) 0 var(--sp-3); }
	.text .claim { max-width: 32ch; }
	.readout :global(sup) { font-size: .7em; vertical-align: .5em; line-height: 0; letter-spacing: -.02em; }
	.rul { touch-action: none; cursor: crosshair; }
	.rul :global(svg) { display: block; width: 100%; height: auto; overflow: visible; }
	.rul:focus-visible { outline: 1px dashed var(--ink); outline-offset: 6px; }
	.rul50 { display: none; }
	.states { display: none; }

	/* the statements plate: a different kind of text, set to be read symbol by symbol */
	.plate { grid-area: plate; margin-top: var(--sp-6); border-top: var(--hair-strong) solid var(--ink); border-bottom: var(--hair-strong) solid var(--ink); padding: var(--sp-3) 0 var(--sp-5); }
	.plate-head { display: flex; gap: var(--sp-4); align-items: baseline; border-bottom: var(--hair) solid var(--ink); padding-bottom: var(--sp-2); margin-bottom: var(--sp-4); list-style: none; cursor: pointer; }
	.plate-head::-webkit-details-marker { display: none; }
	.plate-head h3::before { content: '▸ '; font-size: 10px; vertical-align: .1em; }
	.plate[open] .plate-head h3::before { content: '▾ '; }
	.plate:not([open]) .plate-head { margin-bottom: 0; border-bottom: 0; min-height: 44px; align-items: center; }
	.plate-head:focus-visible { outline: 1px dashed var(--ink); outline-offset: 4px; }
	.plate-head h3 { margin: 0; font: 600 12px/1.3 var(--f-text); letter-spacing: .16em; text-transform: uppercase; }
	.plate-head p { margin: 0; font-size: var(--fs-small); color: var(--muted-text); }
	.clauses { columns: 2; column-gap: 56px; column-rule: var(--hair) solid var(--rule); font-size: 15px; line-height: 1.55; font-variant-numeric: lining-nums; }
	.clause { break-inside: avoid-column; margin: 0 0 var(--sp-4); }
	.clause h4 { margin: 0 0 var(--sp-1); font: 600 12px/1.3 var(--f-text); letter-spacing: .12em; text-transform: uppercase; }
	.clause p { margin: 0 0 var(--sp-2); hyphens: manual; }
	.disp { margin: var(--sp-2) 0 var(--sp-3) var(--sp-5); font-size: 16px; line-height: 1.9; }
	.disp > div { white-space: normal; }
	.plate :global(sub) { font-size: .68em; vertical-align: -.28em; line-height: 0; letter-spacing: .02em; }
	.plate :global(sup) { font-size: .68em; vertical-align: .55em; line-height: 0; }
	.plate :global(.frac) { display: inline-flex; flex-direction: column; vertical-align: -.5em; font-size: .74em; line-height: 1.05; text-align: center; margin: 0 .12em; }
	.plate :global(.frac > span:first-child) { border-bottom: .8px solid currentColor; padding: 0 .12em; }

	.presets { display: flex; flex-wrap: wrap; gap: var(--sp-1) var(--sp-3); margin: var(--sp-3) 0 0; font-size: var(--fs-small); }
	.presets button { border: 0; background: none; padding: 2px 0; font: inherit; color: inherit; cursor: pointer; border-bottom: var(--hair) solid var(--rule); }
	.presets button[aria-pressed='true'] { border-bottom: var(--hair-strong) solid var(--ink); }
	.presets button:focus-visible { outline: 1px dashed var(--ink); outline-offset: 4px; }

	@media screen and (max-width: 980px) {
		.s6 { grid-template-columns: minmax(0, 1fr); grid-template-areas: 'head' 'text' 'read' 'ruler' 'cap' 'prose' 'plate' 'foot'; }
		.read { padding-top: 0; }
		.rul100 { display: none; }
		.rul50 { display: block; }
		.rul50 :global(svg .fig-label) { font-size: 14px; }
		.prose { columns: 1; }
		.clauses { columns: 1; font-size: 15px; }
		.disp { margin-left: var(--sp-3); font-size: 15px; }
		.plate-head { flex-direction: column; gap: 2px; }
		.presets { gap: 0 var(--sp-4); }
		.presets button { min-height: 44px; }
	}
	@media print {
		.s6 { grid-template-columns: 1fr; grid-template-areas: 'head' 'text' 'read' 'ruler' 'states' 'cap' 'prose' 'plate' 'foot'; }
		.presets, .read, .ruler .cap { display: none; }
		.states { display: grid; grid-area: states; grid-template-columns: repeat(3, 1fr); gap: var(--sp-4); font-size: 10pt; margin-top: var(--sp-3); }
		.states p { margin: 0 0 4px; }
		.rul100 :global(.ring), .rul100 :global(.form.ink-pink) { display: none; }
		.clauses { font-size: 10.5pt; }
		.plate { break-before: page; }
		.plate-head h3::before { content: none; }
	}
</style>
