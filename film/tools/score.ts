/**
 * The score: what the press does, frame by frame, derived from the same sheets and display lists
 * that draw the picture. Run from film/: `node tools/score.ts > out/score.json`; tools/sound.py
 * synthesises the soundtrack from it, so every sound has a mark on screen that causes it.
 *
 * Per frame: the shot, η of the registration crosses (the detune of the two tones), whether the
 * pink impression of the crosses is printed, the press's speed (how fast a figure's t moves) and
 * the area printed by passes. Events: an impression (a mark that was not on the sheet before, with
 * its ink, area and position), a stamp (words), a landing (a press coming to rest), a tick (a row or
 * column of perforation holes appearing: the ruler heard), a key entry printed, a cut.
 */
import type { DisplayList, Item, SubPath } from '../../site/core/display.ts';
import { SHOTS, STARTS, TOTAL, keyAt, sheetAt, shotAt } from '../src/timeline.ts';
import { ballList } from '../src/lib/ball.ts';
import type { Sheet } from '../src/lib/sheet.ts';
import { CROSSES, CROSS_SCALE } from '../src/lib/sheet.ts';
import { BEAT, FPS, W } from '../src/lib/grid.ts';

type Mark = { key: string; ink: string; area: number; x: number; kind: 'form' | 'line' | 'mark' };
type Event = { f: number; kind: string; ink?: string; area?: number; x?: number; n?: number };

function polyArea(p: SubPath): number {
  if (p.kind === 'ellipse') return Math.PI * p.rx * p.ry;
  let a = 0;
  for (let i = 0; i < p.pts.length; i++) {
    const [x0, y0] = p.pts[i], [x1, y1] = p.pts[(i + 1) % p.pts.length];
    a += x0 * y1 - x1 * y0;
  }
  return Math.abs(a) / 2;
}
function pathsLength(ps: SubPath[]): number {
  let L = 0;
  for (const p of ps) {
    if (p.kind === 'ellipse') L += Math.PI * (3 * (p.rx + p.ry) - Math.sqrt((3 * p.rx + p.ry) * (p.rx + 3 * p.ry)));
    else for (let i = 1; i < p.pts.length; i++) L += Math.hypot(p.pts[i][0] - p.pts[i - 1][0], p.pts[i][1] - p.pts[i - 1][1]);
  }
  return L;
}
function centreX(ps: SubPath[]): number {
  const p = ps[0];
  if (!p) return 0;
  if (p.kind === 'ellipse') return p.cx;
  return p.pts.reduce((a, q) => a + q[0], 0) / Math.max(1, p.pts.length);
}

/** Marks of a display list placed at (x, y) with scale s, visible up to `reveal` of its width. */
function marksOf(prefix: string, list: DisplayList, x: number, y: number, s: number, reveal = 1): Mark[] {
  const out: Mark[] = [];
  const seen = new Map<string, number>();
  const name = (k: string) => { const i = seen.get(k) ?? 0; seen.set(k, i + 1); return `${prefix}:${k}:${i}`; };
  for (const it of list.items as Item[]) {
    if (it.kind === 'form') {
      const [outer, ...inner] = it.paths;
      const area = (polyArea(outer) - inner.reduce((a, p) => a + polyArea(p), 0)) * s * s * reveal;
      out.push({ key: name(`form:${it.role}:${it.ink}`), ink: it.ink, area: Math.abs(area), x: x + centreX(it.paths) * s, kind: 'form' });
    } else if (it.kind === 'outline') {
      out.push({ key: name(`outline:${it.role}:${it.ink}`), ink: it.ink, area: pathsLength(it.paths) * it.weight * s * s, x: x + centreX(it.paths) * s, kind: 'mark' });
    } else if (it.kind === 'ring') {
      out.push({ key: name(`ring:${it.role}:${it.ink}`), ink: it.ink, area: Math.PI * it.r * it.width * s * s, x: x + it.x * s, kind: 'mark' });
    } else if (it.kind === 'label') {
      out.push({ key: name(`label:${it.text}`), ink: it.ink, area: it.text.length * 13 * 13 * 0.3 * s * s, x: x + it.x * s, kind: 'line' });
    }
  }
  return out;
}

/** Hole rows and columns visible in the perforated forms of a list (the ruler). */
function holes(prefix: string, list: DisplayList, s: number, reveal: number): Map<string, number> {
  const out = new Map<string, number>();
  for (const it of list.items) {
    if (it.kind !== 'form' || !it.holes) continue;
    const xs = new Set<number>(), ys = new Set<number>();
    for (const [hx, hy] of it.holes.centres) {
      if (hx > list.width * reveal) continue;
      xs.add(Math.round(hx * s)); ys.add(Math.round(hy * s));
    }
    out.set(`${prefix}:${it.role}:cols`, xs.size);
    out.set(`${prefix}:${it.role}:rows`, ys.size);
  }
  return out;
}

function sheetMarks(sh: Sheet): { marks: Mark[]; holes: Map<string, number>; pass: number } {
  const marks: Mark[] = [];
  const hs = new Map<string, number>();
  let pass = 0;
  for (const b of sh.balls) {
    const r = b.reveal ?? 1;
    if (r <= 0) continue;
    const list = ballList(b);
    marks.push(...marksOf(`${sh.id}:${b.key}`, list, b.box.x, b.box.y, b.box.s, r));
    for (const [k, v] of holes(`${sh.id}:${b.key}`, list, b.box.s, r)) hs.set(k, v);
    if (r < 1) pass += r;
  }
  for (const p of sh.placed) marks.push(...marksOf(`${sh.id}:${p.key}`, p.list, p.x, p.y, p.s, p.reveal ?? 1));
  for (const l of sh.lines) {
    const area = l.text.length * l.size * l.size * 0.3;
    const x = l.x + (l.anchor === 'end' ? -0.5 : l.anchor === 'middle' ? 0 : 0.5) * l.text.length * l.size * 0.5;
    marks.push({ key: `${sh.id}:line:${l.key}`, ink: l.ink, area, x, kind: 'line' });
    if (l.second) marks.push({ key: `${sh.id}:line:${l.key}:2`, ink: 'pink', area: area * 0.25, x, kind: 'mark' });
    if (l.tint?.ink) marks.push({ key: `${sh.id}:line:${l.key}:tint`, ink: l.tint.ink, area: l.size * l.size * 0.5, x, kind: 'line' });
    if (l.highlight) marks.push({ key: `${sh.id}:line:${l.key}:hl`, ink: 'yellow', area: l.highlight.length * l.size * l.size * 0.6, x, kind: 'form' });
  }
  for (const h of sh.holders) marks.push({ key: `${sh.id}:holder`, ink: 'rule', area: (h.w + h.h) * 2 * 1.5, x: h.x + h.w / 2, kind: 'mark' });
  const cx = (CROSSES[0][0] + CROSSES[1][0]) / 2;
  marks.push({ key: `${sh.id}:reg:ink`, ink: 'ink', area: 4 * 2 * 30 * CROSS_SCALE, x: cx, kind: 'mark' });
  if (sh.eta !== null) marks.push({ key: `${sh.id}:reg:pink`, ink: 'pink', area: 4 * 2 * 30 * CROSS_SCALE, x: cx, kind: 'mark' });
  return { marks, holes: hs, pass };
}

const frames: (number | null)[][] = [];
const events: Event[] = [];
let prev: ReturnType<typeof sheetMarks> | null = null;
let prevSheet: Sheet | null = null;
let prevKey = new Set<string>();
const pressing = new Map<string, number>();

for (let fr = 0; fr < TOTAL; fr++) {
  const { k, f } = shotAt(fr);
  const sh = sheetAt(fr);
  const cur = sheetMarks(sh);
  const cut = !prevSheet || prevSheet.id !== sh.id;
  if (cut) events.push({ f: fr, kind: 'cut' });
  const before = new Map((prev && !cut ? prev.marks : []).map((m) => [m.key, m]));
  for (const m of cur.marks) {
    if (before.has(m.key) || m.area <= 0) continue;
    events.push({ f: fr, kind: m.kind === 'line' ? 'stamp' : 'impress', ink: m.ink, area: Math.round(m.area), x: Math.round(m.x) });
  }
  // the ruler: rows and columns of holes that appear while a form is already on the sheet
  if (prev && !cut) {
    for (const [hk, v] of cur.holes) {
      const was = prev.holes.get(hk);
      if (was !== undefined && v > was) events.push({ f: fr, kind: 'tick', n: v - was, x: W / 2 });
    }
  }
  // the press: how fast each figure's t moves; a landing when it comes to rest
  let speed = 0;
  for (const b of sh.balls) {
    const key = `${sh.id}:${b.key}`;
    const pb = prevSheet && !cut ? prevSheet.balls.find((q) => q.key === b.key) : undefined;
    const dt = pb ? b.t - pb.t : 0;
    speed += Math.max(0, dt);
    if (dt > 1e-9) pressing.set(key, (pressing.get(key) ?? 0) + dt);
    else if (pressing.has(key)) {
      events.push({ f: fr, kind: 'land', area: Math.round((pressing.get(key) ?? 0) * 1000) / 1000, x: Math.round(b.box.x + 210 * b.box.s) });
      pressing.delete(key);
    }
  }
  // the colour bar: an entry printed
  const key = new Set<string>(keyAt(fr));
  for (const id of key) if (!prevKey.has(id)) events.push({ f: fr, kind: 'key', ink: id.split('-')[0] });
  prevKey = key;
  frames.push([k, f, sh.eta, sh.eta === null ? 0 : 1, Math.round(speed * 1e4) / 1e4, Math.round(cur.pass * 1e3) / 1e3]);
  prev = cur;
  prevSheet = sh;
}

const shots = SHOTS.map((s, i) => ({ n: s.n, name: s.name, start: STARTS[i], beats: s.beats, placeholder: !!s.placeholder }));
console.log(JSON.stringify({ fps: FPS, beat: BEAT, total: TOTAL, width: W, shots, columns: ['shot', 'local', 'eta', 'pinkCross', 'press', 'pass'], frames, events }));
