/**
 * The ball slot: the one place where the film asks for a picture of the ball.
 *
 * A slot is plain data (state, view, t, box). Today the picture is the section-1 SVG figure of
 * site/core (ballFigure for the true-scale view, magnifiedFigure for the stretched one); the 3D ball
 * being built in site/core will replace it by changing only `BallSlotView` (src/BallSlot.tsx). The
 * timeline, the scenes' timing and the score do not change: they read the slot, and the score reads
 * the geometry through `ballList`, which stays the core's description of what is printed.
 *
 * Staging (not redrawing): before an impression lands, its words are passed blank to the figure (the
 * figures take their words as a parameter), and items of the roles in `hide` are left out, so that P
 * is not printed before the shot in which it lands.
 */
import type { DisplayList, Item } from '../../../site/core/display.ts';
import type { Section1State } from '../../../site/core/section1.ts';
import { BALL_WORDS, MAG_WORDS, ballFigure, magnifiedFigure } from '../../../site/core/section1.ts';

export type BallView = 'true-scale' | 'magnified';

/** The words of a figure that are printed only once their impression has landed. */
export type BallWordKey = 'twice' | 'bracket' | 'exact' | 'pDisc';

export type BallSlot = {
  /** Stable name of this impression on its sheet (the score keys its marks by it). */
  key: string;
  state: Section1State;
  view: BallView;
  /** Build-up progress, as the core defines it for the figure (see site/core/section1.ts). */
  t: number;
  /** Placement on the 1920 × 1080 frame: top-left corner and uniform scale of sheet units. */
  box: { x: number; y: number; s: number };
  /** Fraction of the figure's width printed so far by a pass from the left (1 = all of it). */
  reveal?: number;
  /** Roles left out (P before it lands); 'label' leaves out the figure's labels (too small to read in a small view). */
  hide?: string[];
  /** Words not yet printed. */
  blank?: BallWordKey[];
};

/** The core's display list for a slot, with the slot's staging applied. */
export function ballList(slot: BallSlot): DisplayList {
  const blank = new Set(slot.blank ?? []);
  const b = (k: BallWordKey) => blank.has(k);
  let list: DisplayList;
  if (slot.view === 'true-scale') {
    list = ballFigure(slot.state, slot.t, { ...BALL_WORDS, pDisc: b('pDisc') ? '' : BALL_WORDS.pDisc });
  } else {
    list = magnifiedFigure(slot.state, slot.t, {
      ...MAG_WORDS,
      twice: (h) => (b('twice') ? '' : MAG_WORDS.twice(h)),
      bracket: (e) => (b('bracket') ? '' : MAG_WORDS.bracket(e)),
      exact: (h) => (b('exact') ? '' : MAG_WORDS.exact(h)),
    });
  }
  const hide = new Set(slot.hide ?? []);
  const keep = (it: Item) =>
    !('role' in it && it.role !== undefined && hide.has(it.role)) &&
    !(it.kind === 'label' && (it.text === '' || hide.has('label')));
  return { ...list, items: list.items.filter(keep) };
}
