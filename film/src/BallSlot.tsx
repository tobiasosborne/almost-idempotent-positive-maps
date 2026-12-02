/**
 * The picture of a ball slot. Today: the core's SVG figure for the slot (ballList → toSvg), placed
 * and scaled on the frame, printed by a pass from the left up to `reveal`. The 3D ball replaces the
 * body of this component (a deterministic render for the slot's state, view and t, in the same box);
 * nothing else in the film changes. It must stay a pure function of the slot.
 */
import { toSvg } from '../../site/core/svg.ts';
import type { BallSlot } from './lib/ball.ts';
import { ballList } from './lib/ball.ts';

export const BallSlotView: React.FC<{ slot: BallSlot }> = ({ slot }) => {
  const reveal = slot.reveal ?? 1;
  if (reveal <= 0) return null;
  const list = ballList(slot);
  const { x, y, s } = slot.box;
  return (
    <div
      style={{
        position: 'absolute', left: x, top: y, width: list.width * s, height: list.height * s,
        clipPath: reveal < 1 ? `inset(-4px ${(1 - reveal) * 100}% -4px -4px)` : undefined,
        mixBlendMode: 'multiply',
      }}
      dangerouslySetInnerHTML={{ __html: toSvg(list, { decorative: true }).replace('<svg ', `<svg width="${list.width * s}" height="${list.height * s}" `) }}
    />
  );
};
