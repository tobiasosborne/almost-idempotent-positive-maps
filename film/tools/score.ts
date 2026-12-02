/**
 * The score: what the press does, frame by frame, derived from the same sheets and display lists
 * that draw the picture. Run from film/: `node tools/score.ts > out/score.json`; tools/sound.py
 * synthesises the soundtrack from it, so every sound has a mark on screen that causes it.
 *
 * Per frame: the shot, η of the registration crosses (the detune of the two tones), whether the
 * pink impression of the crosses is printed, and the press: how much printed area grows that frame
 * (a ball being pressed, bars growing, a tape being laid). Events: an impression (a mark that was
 * not on the sheet before, with its ink, area and position), a stamp (words), a second impression
 * of words (pink offset by η, or green dead on), a landing (a press coming to rest), a tick (a row
 * of perforation holes appearing: the ruler heard), a key entry printed, a cut.
 */
import type { DisplayList, Item, SubPath } from '../../site/core/display.ts';
import type { Solid } from '../../site/core/ball3d.ts';
import type { Mat3 } from '../../site/engine/index.ts';
import { BALL3D_BOX } from '../../site/core/ball3d.ts';
import { SHOTS, STARTS, TOTAL, sheetAt, shotAt } from '../src/timeline.ts';
import { ballPicture } from '../src/lib/ball.ts';
import type { Sheet } from '../src/lib/sheet.ts';
import { CROSSES, CROSS_SCALE } from '../src/lib/sheet.ts';
import { BEAT, FPS, W } from '../src/lib/grid.ts';

type Mark = { key: string; ink: string; area: number; x: number; kind: 'form' | 'line' | 'mark' | 'second'; eta?: number };
type Event = { f: number; kind: string; ink?: string; area?: number; x?: number; n?: number; eta?: number };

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

/** Marks of a display list placed at (x, y) with scale s. */
function marksOf(prefix: string, list: DisplayList, x: number, y: number, s: number): Mark[] {
  const out: Mark[] = [];
  const seen = new Map<string, number>();
  const name = (k: string) => { const i = seen.get(k) ?? 0; seen.set(k, i + 1); return `${prefix}:${k}:${i}`; };
  for (const it of list.items as Item[]) {
    if (it.kind === 'form') {
      const [outer, ...inner] = it.paths;
      const area = (polyArea(outer) - inner.reduce((a, p) => a + polyArea(p), 0)) * s * s;
      out.push({ key: name(`form:${it.role}:${it.ink}`), ink: it.ink, area: Math.abs(area), x: x + centreX(it.paths) * s, kind: 'form' });
    } else if (it.kind === 'outline') {
      out.push({ key: name(`outline:${it.role}:${it.ink}`), ink: it.ink, area: pathsLength(it.paths) * it.weight * s * s, x: x + centreX(it.paths) * s, kind: 'mark' });
    } else if (it.kind === 'ring') {
      out.push({ key: name(`ring:${it.role}:${it.ink}`), ink: it.ink, area: Math.PI * it.r * it.width * s * s, x: x + it.x * s, kind: 'mark' });
    } else if (it.kind === 'label' && it.text) {
      out.push({ key: name(`label:${it.text}`), ink: it.ink, area: it.text.length * 13 * 13 * 0.3 * s * s, x: x + it.x * s, kind: 'line' });
    }
  }
  return out;
}

/** Area of a solid M·(unit ball) as seen in the view: an ellipse of area π·√det(AAᵀ)·R², A the 2×3 projection of M. */
function solidArea(M: Mat3, basis: number[][], R: number): number {
  const A = [0, 1].map((r) => [0, 1, 2].map((c) => basis[r][0] * M[0][c] + basis[r][1] * M[1][c] + basis[r][2] * M[2][c]));
  const g = (i: number, j: number) => A[i][0] * A[j][0] + A[i][1] * A[j][1] + A[i][2] * A[j][2];
  return Math.PI * Math.sqrt(Math.max(0, g(0, 0) * g(1, 1) - g(0, 1) ** 2)) * R * R;
}

/** Rows of holes visible in the perforated forms of a list (the ruler). */
function holeRows(prefix: string, list: DisplayList): Map<string, number> {
  const out = new Map<string, number>();
  list.items.forEach((it, i) => {
    if (it.kind !== 'form' || !it.holes) return;
    out.set(`${prefix}:${i}`, it.holes.centres.length);
  });
  return out;
}

function sheetMarks(sh: Sheet): { marks: Mark[]; holes: Map<string, number> } {
  const marks: Mark[] = [];
  const hs = new Map<string, number>();
  for (const b of sh.balls) {
    const pic = ballPicture(b);
    const pre = `${sh.id}:${b.key}`;
    marks.push(...marksOf(pre, pic.overlay, b.box.x, b.box.y, b.box.s));
    if (pic.kind === '3d') {
      const R = BALL3D_BOX.R * b.box.s;
      // the solids: the ball (cyan) and, where once and twice differ, the pink set difference
      let twice = 0;
      for (const s of pic.scene.solids as Solid[]) if (s.use === 'mask') twice = solidArea(s.M, pic.scene.basis, R);
      for (const s of pic.scene.solids as Solid[]) {
        if (s.use === 'mask') continue;
        const a = solidArea(s.M, pic.scene.basis, R) - (s.use === 'print-outside-mask' ? twice : 0);
        marks.push({ key: `${pre}:solid:${s.role}:${s.ink}`, ink: s.ink, area: Math.max(0, a), x: b.box.x + BALL3D_BOX.cx * b.box.s, kind: 'form' });
      }
    }
  }
  for (const p of sh.placed) {
    marks.push(...marksOf(`${sh.id}:${p.key}`, p.list, p.x, p.y, p.s));
    for (const [k, v] of holeRows(`${sh.id}:${p.key}`, p.list)) hs.set(k, v);
  }
  for (const l of sh.lines) {
    const n = l.text.replace(/\n/g, '').length;
    const area = n * l.size * l.size * 0.3;
    const x = l.x + (l.anchor === 'end' ? -0.5 : l.anchor === 'middle' ? 0 : 0.5) * Math.min(n, 40) * l.size * 0.5;
    marks.push({ key: `${sh.id}:line:${l.key}`, ink: l.ink, area, x, kind: 'line' });
    if (l.second) marks.push({ key: `${sh.id}:line:${l.key}:2`, ink: l.second.ink, area: area * 0.25, x, kind: 'second', eta: l.second.eta });
    if (l.tint?.ink) marks.push({ key: `${sh.id}:line:${l.key}:tint`, ink: l.tint.ink, area: l.size * l.size * 0.5, x, kind: 'form' });
    if (l.highlight) marks.push({ key: `${sh.id}:line:${l.key}:hl`, ink: 'yellow', area: l.highlight.length * l.size * l.size * 0.6, x, kind: 'form' });
  }
  if (sh.slug) marks.push({ key: `${sh.id}:slug`, ink: 'muted', area: 60 * 34 * 34 * 0.3, x: W / 3, kind: 'line' });
  const cx = (CROSSES[0][0] + CROSSES[1][0]) / 2;
  marks.push({ key: `reg:ink`, ink: 'ink', area: 4 * 2 * 30 * CROSS_SCALE, x: cx, kind: 'mark' });
  if (sh.eta !== null) marks.push({ key: `reg:pink`, ink: 'pink', area: 4 * 2 * 30 * CROSS_SCALE, x: cx, kind: 'mark' });
  return { marks, holes: hs };
}

const frames: (number | null)[][] = [];
const events: Event[] = [];
let prev: ReturnType<typeof sheetMarks> | null = null;
let prevSheet: Sheet | null = null;
let prevKey = new Set<string>();
let growing = 0;

for (let fr = 0; fr < TOTAL; fr++) {
  const { k, f } = shotAt(fr);
  const sh = sheetAt(fr);
  const cur = sheetMarks(sh);
  const cut = !prevSheet || prevSheet.shot !== sh.shot && prevSheet.id !== sh.id;
  if (!prevSheet || prevSheet.shot !== sh.shot) events.push({ f: fr, kind: 'cut' });
  const before = new Map((prev && !cut ? prev.marks : []).map((m) => [m.key, m]));
  // the press: printed area that grows on marks already on the sheet (the ball pressed, bars, tape)
  let grow = 0;
  for (const m of cur.marks) {
    const was = before.get(m.key);
    // (a ball's marks change area when the camera turns too; its press is counted from t below)
    if (was) { if (!m.key.includes(':ball') && (m.kind === 'form' || m.kind === 'mark')) grow += Math.abs(m.area - was.area) * (m.kind === 'mark' ? 4 : 1); continue; }
    if (m.area <= 0) continue;
    const kind = m.kind === 'line' ? 'stamp' : m.kind === 'second' ? 'second' : 'impress';
    events.push({ f: fr, kind, ink: m.ink, area: Math.round(m.area), x: Math.round(m.x), ...(m.eta !== undefined ? { eta: m.eta } : {}) });
  }
  if (prevSheet && !cut) for (const b of sh.balls) {
    const pb = prevSheet.balls.find((q) => q.key === b.key);
    if (pb) grow += Math.abs(b.t - pb.t) * 100000;
  }
  const press = Math.min(1, grow / 4000);
  if (press > 0.02) growing += press;
  else if (growing > 1.5) { events.push({ f: fr, kind: 'land', area: Math.round(Math.min(growing, 20) * 100) / 100, x: W / 2 }); growing = 0; }
  else growing = 0;
  // the ruler: holes that open on a tape already on the sheet, heard as ticks (one per 40 holes)
  if (prev && !cut) {
    for (const [hk, v] of cur.holes) {
      const was = prev.holes.get(hk) ?? 0;
      const n = Math.floor(v / 40) - Math.floor(was / 40);
      if (n > 0) events.push({ f: fr, kind: 'tick', n: Math.min(n, 4), x: W / 2 });
    }
  }
  // the key: an entry printed
  const key = new Set<string>(sh.key.map((q) => q.id));
  for (const id of key) if (!prevKey.has(id)) events.push({ f: fr, kind: 'key', ink: id.split('-')[0] });
  prevKey = key;
  frames.push([k, f, sh.eta, sh.eta === null ? 0 : 1, Math.round(press * 1e4) / 1e4, 0]);
  prev = cur;
  prevSheet = sh;
}

const shots = SHOTS.map((s, i) => ({ n: s.n, name: s.name, start: STARTS[i], beats: s.beats }));
console.log(JSON.stringify({ fps: FPS, beat: BEAT, total: TOTAL, width: W, shots, columns: ['shot', 'local', 'eta', 'pinkCross', 'press', 'pass'], frames, events }));
