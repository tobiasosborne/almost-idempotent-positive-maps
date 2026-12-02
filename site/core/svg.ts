/**
 * The one renderer: display list → SVG markup (a string). Used as is by the page (Svelte `{@html}`),
 * by print (the same HTML), and by the film (a DOM-based video renderer loads the same markup).
 *
 * Colours are never written as values: every mark refers to a custom property of
 * site/design/tokens.css (`var(--pink)`, `var(--a-cyan)`, `var(--pink-text)`, …), and every printed
 * mark carries `mix-blend-mode: multiply`, so overlaps darken as on a press. Text sizes and faces
 * come from the classes in marks.css (`fig-label`, `fig-small`, `fig-num`), which the page may
 * resize at narrow widths.
 */
import type { Coverage, DisplayList, Ink, Item, SubPath, TextInk } from './display.ts';

/** Geometry of the registration cross in sheet units; equal to --reg-arm and --reg-ring (tested). */
export const REG_ARM = 15;
export const REG_RING = 8;
/** Offset of the second impression per unit of η, in sheet units; equal to --reg-scale (tested). */
export const REG_SCALE = 140;

const f = (x: number) => {
  const r = Math.round(x * 100) / 100;
  return Object.is(r, -0) ? '0' : String(r);
};

const inkVar = (k: Ink) => `var(--${k})`;
const textVar = (k: TextInk) => (k === 'ink' ? 'var(--ink)' : `var(--${k}-text)`);
const coverageCss = (c: Coverage) => (typeof c === 'number' ? f(c) : `var(--${c})`);

/** SVG path data of a list of sub-paths. */
export function pathData(paths: SubPath[]): string {
  let d = '';
  for (const p of paths) {
    if (p.kind === 'ellipse') {
      const { cx, cy, rx, ry } = p;
      d += `M${f(cx - rx)} ${f(cy)}a${f(rx)} ${f(ry)} 0 1 0 ${f(2 * rx)} 0a${f(rx)} ${f(ry)} 0 1 0 ${f(-2 * rx)} 0Z`;
    } else if (p.pts.length > 0) {
      d += p.pts.map(([x, y], i) => `${i ? 'L' : 'M'}${f(x)} ${f(y)}`).join('') + (p.closed ? 'Z' : '');
    }
  }
  return d;
}

/** Path data of a circle (used for perforation holes). */
function circleData(x: number, y: number, r: number): string {
  return `M${f(x - r)} ${f(y)}a${f(r)} ${f(r)} 0 1 0 ${f(2 * r)} 0a${f(r)} ${f(r)} 0 1 0 ${f(-2 * r)} 0Z`;
}

const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/"/g, '&quot;');

function crossMarkup(stroke: string, dx: number, dy = dx): string {
  return `<g transform="translate(${f(dx)} ${f(dy)})" style="stroke:${stroke};mix-blend-mode:multiply" fill="none" stroke-width="0.8">` +
    `<circle r="${REG_RING}"/><path d="M${-REG_ARM} 0H${REG_ARM}M0 ${-REG_ARM}V${REG_ARM}"/></g>`;
}

/** The markup of one item. */
export function itemMarkup(it: Item): string {
  switch (it.kind) {
    case 'form': {
      let d = pathData(it.paths);
      if (it.holes) for (const [x, y] of it.holes.centres) d += circleData(x, y, it.holes.r);
      if (!d) return '';
      return `<path class="form ink-${it.ink}" d="${d}" fill-rule="${it.fillRule ?? 'evenodd'}" style="fill:${inkVar(it.ink)};fill-opacity:${coverageCss(it.coverage)};mix-blend-mode:multiply"/>`;
    }
    case 'outline': {
      const d = pathData(it.paths);
      if (!d) return '';
      const dash = it.dash ? ` stroke-dasharray="${f(it.dash[0])} ${f(it.dash[1])}"` : '';
      return `<path class="outline ink-${it.ink}" d="${d}" fill="none" stroke-width="${f(it.weight)}"${dash} style="stroke:${inkVar(it.ink)};mix-blend-mode:multiply"/>`;
    }
    case 'ring': {
      const r = it.r - it.width / 2;
      const fill = it.knockout ? 'var(--paper)' : 'none';
      return `<circle class="ring ink-${it.ink}" cx="${f(it.x)}" cy="${f(it.y)}" r="${f(r)}" stroke-width="${f(it.width)}" style="fill:${fill};stroke:${inkVar(it.ink)}${it.knockout ? '' : ';mix-blend-mode:multiply'}"/>`;
    }
    case 'label': {
      const cls = `fig-${it.size}${it.face === 'num' ? ' fig-num' : ''}`;
      return `<text class="${cls}" x="${f(it.x)}" y="${f(it.y)}" text-anchor="${it.anchor}" style="fill:${textVar(it.ink)}">${esc(it.text)}</text>`;
    }
    case 'regcross': {
      let second = '';
      if (it.eta !== null) {
        const d = Math.min(it.eta * REG_SCALE, it.max ?? Infinity);
        const [ux, uy] = it.dir ?? [Math.SQRT1_2, Math.SQRT1_2];
        second = crossMarkup('var(--pink)', d * ux, d * uy);
      }
      return `<g class="regcross" transform="translate(${f(it.x)} ${f(it.y)})">${crossMarkup('var(--ink)', 0)}${second}</g>`;
    }
  }
}

/** The markup of every item, in order (later items print over earlier ones). */
export function svgInner(list: DisplayList): string {
  return list.items.map(itemMarkup).join('');
}

/** A complete <svg> element for a display list, scaled to its container's width. */
export function toSvg(list: DisplayList, opts: { className?: string; decorative?: boolean } = {}): string {
  const cls = opts.className ? ` class="${esc(opts.className)}"` : '';
  const a11y = opts.decorative ? ' aria-hidden="true"' : ` role="img" aria-label="${esc(list.alt)}"`;
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${f(list.width)} ${f(list.height)}"${cls}${a11y}>${svgInner(list)}</svg>`;
}
