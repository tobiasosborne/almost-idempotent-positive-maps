/**
 * A sheet → SVG markup, through the one renderer of site/core (svgInner). The film adds only what
 * the core has no item for: lines of words at film sizes with their second impressions, the key
 * lines and the slug. Colours are the tokens' custom properties; every mark multiplies.
 */
import type { DisplayList, TextInk } from '../../../site/core/display.ts';
import { svgInner } from '../../../site/core/svg.ts';
import type { Line, Placed, Second, Sheet } from './sheet.ts';
import { CROSS_SCALE, M, SLUG_TEXT, crosses, offsetPx } from './sheet.ts';
import { W, H } from './grid.ts';

const f = (x: number) => String(Math.round(x * 100) / 100);
const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
const textVar = (k: TextInk) => (k === 'ink' ? 'var(--ink)' : `var(--${k}-text)`);

/** The film's faces: the tokens' families; numbers in the text face with tabular lining figures (the page's rule). */
const FACE = { text: "var(--f-text), 'NSMathFilm'", title: 'var(--f-title)' };

const SUP: Record<string, string> = { '⁰': '0', '¹': '1', '²': '2', '³': '3', '⁴': '4', '⁵': '5', '⁶': '6', '⁷': '7', '⁸': '8', '⁹': '9', '⁻': '−' };

/** Words as SVG text runs; superscripts as raised digits of the same face (no face has ⁻). */
function runs(text: string, size: number): string {
  const up = f(size * 0.36);
  let out = '', sup = false;
  for (const ch of Array.from(text)) {
    const s = SUP[ch];
    if (s !== undefined && !sup) { out += `<tspan dy="-${up}" font-size="62%">`; sup = true; }
    if (s === undefined && sup) { out += `</tspan><tspan dy="${up}">​</tspan>`; sup = false; }
    out += esc(s ?? ch);
  }
  return out + (sup ? '</tspan>' : '');
}

function textEl(l: Line, paint: string, dx: number, first: boolean): string {
  const sub = l.highlight ?? l.tint?.sub;
  let inner = runs(l.text, l.size);
  if (sub && l.text.includes(sub)) {
    const i = l.text.indexOf(sub);
    const attr = !first ? '' : l.highlight ? ' data-hl="1"' : ` style="fill:${l.tint?.ink ? textVar(l.tint.ink) : 'none'}"`;
    inner = runs(l.text.slice(0, i), l.size) + `<tspan${attr}>${runs(sub, l.size)}</tspan>` + runs(l.text.slice(i + sub.length), l.size);
  }
  const title = l.face === 'title';
  const style = `font-family:${FACE[l.face]};font-size:${f(l.size)}px;font-weight:${l.weight ?? (title ? 'var(--fw-title)' : 400)};${paint};mix-blend-mode:multiply` +
    (title ? ';letter-spacing:var(--ls-title);text-transform:uppercase' : ';font-variant-numeric:lining-nums tabular-nums');
  return `<text x="${f(l.x + dx)}" y="${f(l.y + dx)}" text-anchor="${l.anchor ?? 'start'}" style="${style}">${inner}</text>`;
}

/** The paint of a second impression: a hairline in pink or green (Φ² is a pink hairline; exact is green). */
function secondPaint(s: Second, size: number): string {
  const w = s.ink === 'green' ? Math.max(2, size * 0.03) : Math.max(1.4, size * 0.02);
  return `fill:none;stroke:var(--${s.ink});stroke-width:${f(w)}px;stroke-linejoin:round`;
}

/** A line of words, and its second impression when it has landed. */
export function lineMarkup(l: Line): string {
  let out = '';
  l.text.split('\n').forEach((p, i) => {
    const one = { ...l, text: p, y: l.y + i * l.size * 1.12 };
    out += textEl(one, `fill:${textVar(l.ink)}`, 0, true);
    if (l.second) out += textEl(one, secondPaint(l.second, l.size), offsetPx(l.second.eta), false);
  });
  return out;
}

/** A display list placed at (x, y) with scale s. */
export function placedMarkup(list: DisplayList, x: number, y: number, s: number): string {
  return `<g transform="translate(${f(x)} ${f(y)}) scale(${f(s)})">${svgInner(list)}</g>`;
}

function placed(p: Placed): string {
  let out = placedMarkup(p.list, p.x, p.y, p.s);
  if (p.second) {
    const d = offsetPx(p.second.eta);
    // the second impression of a placed form: its outlines again as hairlines in the second ink
    const items = p.list.items.flatMap((it) => (it.kind === 'outline' ? [{ ...it, ink: p.second!.ink, weight: it.weight * 0.9 }] : []));
    out += placedMarkup({ ...p.list, items }, p.x + d, p.y + d, p.s);
  }
  return out;
}

const SW: Record<string, string> = {
  ink: '<rect width="44" height="20" style="fill:var(--ink)"/>',
  pink: '<rect width="44" height="20" style="fill:var(--pink);fill-opacity:var(--a-pink)"/>',
  green: '<rect width="44" height="20" style="fill:var(--green)"/>',
  cyan: '<rect width="44" height="20" style="fill:var(--cyan);fill-opacity:var(--a-cyan)"/>',
  yellow: '<rect width="44" height="20" style="fill:var(--yellow)"/>',
  'pink-over-cyan': '<rect width="44" height="20" style="fill:var(--cyan);fill-opacity:var(--a-cyan);mix-blend-mode:multiply"/><rect width="44" height="20" style="fill:var(--pink);fill-opacity:var(--a-pink);mix-blend-mode:multiply"/>',
  crosses: '',
};

/** Everything on the sheet except the ball slots (rendered underneath by the ball slot component). */
export function sheetMarkup(sheet: Sheet): string {
  let body = placedMarkup(crosses(sheet.eta), 0, 0, CROSS_SCALE);
  for (const p of sheet.placed) body += placed(p);
  for (const l of sheet.lines) body += lineMarkup(l);
  // key lines: bottom left, one above the other, legible
  sheet.key.forEach((k, i) => {
    const y = M.bottom + 40 - (sheet.key.length - 1 - i) * 44;
    const sw = SW[k.id] ? `<g transform="translate(${M.left} ${y - 18})" style="mix-blend-mode:multiply">${SW[k.id]}</g>` : '';
    const x = SW[k.id] ? M.left + 60 : M.left;
    body += sw + `<text x="${x}" y="${y}" style="font-family:var(--f-text);font-size:30px;fill:var(--ink);mix-blend-mode:multiply">${esc(k.text)}</text>`;
  });
  if (sheet.slug) body += `<text x="${M.left}" y="1046" style="font-family:var(--f-text);font-size:34px;fill:var(--muted-text);font-variant-numeric:tabular-nums lining-nums">${esc(SLUG_TEXT)}</text>`;
  return `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" width="${W}" height="${H}" style="overflow:hidden">${body}</svg>`;
}
