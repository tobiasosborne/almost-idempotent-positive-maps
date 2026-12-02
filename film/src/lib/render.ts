/**
 * A sheet → SVG markup, through the one renderer of site/core (svgInner). The film adds only what
 * the core has no item for: lines of words at film sizes, and the plain holding frames of the shots
 * whose figures are not built yet. Colours are the tokens' custom properties; every mark multiplies.
 */
import type { DisplayList, TextInk } from '../../../site/core/display.ts';
import { svgInner } from '../../../site/core/svg.ts';
import type { KeyId } from '../../../site/core/furniture.ts';
import type { Holder, Line, Sheet } from './sheet.ts';
import { CROSS_SCALE, FURN, crosses, furniture, offsetPx } from './sheet.ts';
import { W, H } from './grid.ts';

const f = (x: number) => String(Math.round(x * 100) / 100);
const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const textVar = (k: TextInk) => (k === 'ink' ? 'var(--ink)' : `var(--${k}-text)`);

/** The film's faces: the tokens' families, with the film's extra glyph fallback (film.css). */
const FACE = {
  text: "var(--f-text), 'NSMathFilm'",
  num: "var(--f-num), 'NSMathFilm'",
  title: 'var(--f-title)',
};

const SUP: Record<string, string> = { '⁰': '0', '¹': '1', '²': '2', '³': '3', '⁴': '4', '⁵': '5', '⁶': '6', '⁷': '7', '⁸': '8', '⁹': '9', '⁻': '−' };

/**
 * Words as SVG text runs. Superscript characters are set as raised digits of the same face (the
 * faces lack a superscript minus, so 10⁻¹¹⁰⁸ would otherwise mix two fonts); the words are unchanged.
 */
function runs(text: string, size: number): string {
  const up = f(size * 0.36);
  let out = '', sup = false;
  for (const ch of Array.from(text)) {
    const s = SUP[ch];
    if (s !== undefined && !sup) { out += `<tspan dy="-${up}" font-size="62%">`; sup = true; }
    if (s === undefined && sup) { out += `</tspan><tspan dy="${up}">\u200b</tspan>`; sup = false; }
    out += esc(s ?? ch);
  }
  return out + (sup ? '</tspan>' : '');
}

/** One text element: `paint` is the fill (or, for a second impression, the pink hairline). */
function textEl(l: Line, paint: string, dx: number): string {
  const sub = l.highlight ?? l.tint?.sub;
  let inner = runs(l.text, l.size);
  if (sub && l.text.includes(sub)) {
    const i = l.text.indexOf(sub);
    const attr = dx !== 0 ? '' : l.highlight ? ' data-hl="1"' : ` style="fill:${l.tint?.ink ? textVar(l.tint.ink) : 'none'}"`;
    inner = runs(l.text.slice(0, i), l.size) + `<tspan${attr}>${runs(sub, l.size)}</tspan>` + runs(l.text.slice(i + sub.length), l.size);
  }
  const title = l.face === 'title';
  const style = `font-family:${FACE[l.face]};font-size:${f(l.size)}px;${paint};mix-blend-mode:multiply` +
    (title ? ';font-weight:var(--fw-title);letter-spacing:var(--ls-title);text-transform:uppercase' : ';font-variant-numeric:lining-nums tabular-nums');
  return `<text x="${f(l.x + dx)}" y="${f(l.y + dx)}" text-anchor="${l.anchor ?? 'start'}" style="${style}">${inner}</text>`;
}

/** A line of words, and its second impression in pink when it has one. */
export function lineMarkup(l: Line): string {
  const parts = l.text.split('\n');
  let out = '';
  parts.forEach((p, i) => {
    const one = { ...l, text: p, y: l.y + i * l.size * 1.08 };
    out += textEl(one, `fill:${textVar(l.ink)}`, 0);
    // the second impression: Φ² is a pink hairline (GRAMMAR §3), offset by η on the diagonal
    if (l.second) out += textEl(one, `fill:none;stroke:var(--pink);stroke-width:${f(Math.max(1.2, l.size * 0.016))}px`, offsetPx(l.second.eta));
  });
  return out;
}

function holderMarkup(h: Holder): string {
  return `<rect x="${f(h.x)}" y="${f(h.y)}" width="${f(h.w)}" height="${f(h.h)}" fill="none" style="stroke:var(--rule)" stroke-width="1.5" stroke-dasharray="10 8"/>` +
    `<text x="${f(h.x + 24)}" y="${f(h.y + 44)}" style="font-family:var(--f-text);font-size:22px;fill:var(--muted-text)">${esc(h.note)}</text>`;
}

/** A display list placed at (x, y) with scale s, printed so far up to `reveal` of its width. */
export function placedMarkup(list: DisplayList, x: number, y: number, s: number, reveal = 1, id = ''): string {
  if (reveal <= 0) return '';
  const clip = reveal < 1 ? `<clipPath id="rv${id}"><rect x="-4" y="-4" width="${f(list.width * reveal + 4)}" height="${f(list.height + 8)}"/></clipPath>` : '';
  const cp = reveal < 1 ? ` clip-path="url(#rv${id})"` : '';
  return `<g transform="translate(${f(x)} ${f(y)}) scale(${f(s)})">${clip}<g${cp}>${svgInner(list)}</g></g>`;
}

/** Everything on the sheet except the ball slots (rendered underneath by the ball slot component). */
export function sheetMarkup(sheet: Sheet, key: Set<KeyId>): string {
  let body = placedMarkup(furniture(sheet, key), 0, 0, FURN) + placedMarkup(crosses(sheet.eta), 0, 0, CROSS_SCALE);
  for (const h of sheet.holders) body += holderMarkup(h);
  sheet.placed.forEach((p, i) => { body += placedMarkup(p.list, p.x, p.y, p.s, p.reveal ?? 1, `p${i}`); });
  for (const l of sheet.lines) body += lineMarkup(l);
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}">${body}</svg>`;
}
