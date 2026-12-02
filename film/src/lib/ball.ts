/**
 * The ball slot: the one place where the film asks for a picture of the ball.
 *
 * A slot is plain data (state, view, t, box). The view is a true 3D view (azimuth and elevation of
 * an orthographic camera, site/core/ball3d.ts), drawn by the page's three.js renderer with the
 * page's default screen (`SCREENS.rows`). The magnified side view left the page on 2 Dec 2026, and
 * the film with it. The score reads the same descriptions (`ballPicture`), so sound and picture
 * come from one geometry.
 *
 * Staging (not redrawing): items of the roles in `hide` are left out (P before it lands), and words
 * listed in `blank` are not yet printed.
 */
import type { DisplayList, Item } from '../../../site/core/display.ts';
import type { Section1State } from '../../../site/core/section1.ts';
import type { Ball3D, View } from '../../../site/core/ball3d.ts';
import { BALL3D_WORDS, SCREENS, ball3d } from '../../../site/core/ball3d.ts';
import { press } from '../../../site/core/press.ts';

export type BallView = View;

/** Words of a figure that are printed only once their impression has landed. */
export type BallWordKey = 'twice' | 'bracket' | 'exact' | 'pDisc' | 'once' | 'point' | 'axes';

export type BallSlot = {
  key: string;
  state: Section1State;
  view: BallView;
  /** Build-up progress, as the core defines it (ball3d.ts / section1.ts). */
  t: number;
  /** Placement on the 1920 × 1080 frame: top-left corner and uniform scale of sheet units. */
  box: { x: number; y: number; s: number };
  hide?: string[];
  blank?: BallWordKey[];
};

export type BallPicture = { kind: '3d'; scene: Ball3D; overlay: DisplayList };

function stage(list: DisplayList, hide: Set<string>, drop: (it: Item) => boolean): DisplayList {
  const keep = (it: Item) =>
    !('role' in it && it.role !== undefined && hide.has(it.role)) &&
    !(it.kind === 'label' && (it.text === '' || hide.has('label'))) && !drop(it);
  return { ...list, items: list.items.filter(keep) };
}

/** The core's description of a slot, with the slot's staging applied. */
export function ballPicture(slot: BallSlot): BallPicture {
  const blank = new Set(slot.blank ?? []);
  const b = (k: BallWordKey) => blank.has(k);
  const hide = new Set(slot.hide ?? []);
  const words = {
    ...BALL3D_WORDS,
    point: b('point') ? '' : BALL3D_WORDS.point,
    pDisc: b('pDisc') ? '' : BALL3D_WORDS.pDisc,
    axes: (b('axes') ? ['', '', ''] : BALL3D_WORDS.axes) as [string, string, string],
  };
  // the page's default screen: dots on the surface in rows 0.1 apart in height, printed again in
  // pink where Φ twice carries them
  const scene = ball3d(press(slot.state.delta), slot.state.point, slot.view, SCREENS.rows, slot.t, words);
  return { kind: '3d', scene, overlay: stage(scene.overlay, hide, () => false) };
}
