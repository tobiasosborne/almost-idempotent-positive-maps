/**
 * The picture of a ball slot: the page's three.js renderer (site/web/src/lib/three/ballRenderer.ts)
 * prints the solids of site/core/ball3d.ts on a canvas that multiplies onto the paper, and the one
 * SVG renderer prints the overlay (contours, rings, labels) over it. Deterministic: a slot gives
 * one image. The magnified side view is the core's SVG figure alone.
 */
import { useLayoutEffect, useRef } from 'react';
import { toSvg } from '../../site/core/svg.ts';
import type { BallSlot } from './lib/ball.ts';
import { ballPicture } from './lib/ball.ts';
import type { BallRenderer } from '../../site/web/src/lib/three/ballRenderer.ts';
import { createBallRenderer, readInks } from '../../site/web/src/lib/three/ballRenderer.ts';

const renderers = new WeakMap<HTMLCanvasElement, BallRenderer | null>();

export const BallSlotView: React.FC<{ slot: BallSlot }> = ({ slot }) => {
  const pic = ballPicture(slot);
  const { x, y, s } = slot.box;
  const w = pic.overlay.width * s, h = pic.overlay.height * s;
  const canvas = useRef<HTMLCanvasElement>(null);
  const wrap = useRef<HTMLDivElement>(null);
  useLayoutEffect(() => {
    if (pic.kind !== '3d' || !canvas.current || !wrap.current) return;
    let r = renderers.get(canvas.current);
    if (r === undefined) { r = createBallRenderer(canvas.current); renderers.set(canvas.current, r); }
    if (!r) throw new Error('WebGL 2 is not available: render with --gl=angle');
    r.render(pic.scene, readInks(wrap.current), w);
  });
  const svg = toSvg(pic.overlay, { decorative: true }).replace('<svg ', `<svg width="${w}" height="${h}" style="position:absolute;left:0;top:0;overflow:visible" `);
  return (
    <div ref={wrap} style={{ position: 'absolute', left: x, top: y, width: w, height: h, mixBlendMode: 'multiply' }}>
      {pic.kind === '3d' ? <canvas ref={canvas} style={{ position: 'absolute', left: 0, top: 0, width: w, height: h, mixBlendMode: 'multiply' }} /> : null}
      <div style={{ position: 'absolute', inset: 0, mixBlendMode: 'multiply' }} dangerouslySetInnerHTML={{ __html: svg }} />
    </div>
  );
};
