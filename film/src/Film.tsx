import { useLayoutEffect, useRef, useState } from 'react';
import { AbsoluteFill, continueRender, delayRender, staticFile, useCurrentFrame } from 'remotion';
import { Audio } from '@remotion/media';
import '../../site/design/tokens.css';
import '../../site/core/marks.css';
import './film.css';
import { sheetAt } from './timeline.ts';
import { sheetMarkup } from './lib/render.ts';
import { BallSlotView } from './BallSlot.tsx';

/** Wait for the three faces and the glyph fallbacks before the first frame is captured. */
function useFonts(): boolean {
  const [handle] = useState(() => delayRender('fonts'));
  const [ready, setReady] = useState(false);
  useLayoutEffect(() => {
    const specs = ['560 92px Jost', '56px Commissioner', '600 13px Commissioner', '56px NSMath', '56px NSMathFilm'];
    Promise.all(specs.map((s) => document.fonts.load(s, 'Φη≤ℝ𝕆∘'))).then(() => document.fonts.ready).then(() => { setReady(true); continueRender(handle); });
  }, [handle]);
  return ready;
}

/** Yellow under the highlighted words (grammar: a value inside the theorem's range), fitted to the set words. */
function fitHighlights(root: HTMLDivElement | null) {
  if (!root) return;
  root.querySelectorAll('rect[data-hl-form]').forEach((r) => r.remove());
  root.querySelectorAll<SVGTSpanElement>('tspan[data-hl]').forEach((t) => {
    const text = t.closest('text');
    if (!text) return;
    // the extent of the highlighted characters themselves (a tspan's bbox is not reliable)
    let x0 = Infinity, y0 = Infinity, x1 = -Infinity, y1 = -Infinity;
    for (let i = 0; i < t.getNumberOfChars(); i++) {
      const e = t.getExtentOfChar(i);
      x0 = Math.min(x0, e.x); y0 = Math.min(y0, e.y); x1 = Math.max(x1, e.x + e.width); y1 = Math.max(y1, e.y + e.height);
    }
    const b = { x: x0, y: y0, width: x1 - x0, height: y1 - y0 };
    const r = document.createElementNS('http://www.w3.org/2000/svg', 'rect');
    r.setAttribute('data-hl-form', '1');
    r.setAttribute('x', String(b.x - 5));
    r.setAttribute('y', String(b.y + b.height * 0.06));
    r.setAttribute('width', String(b.width + 10));
    r.setAttribute('height', String(b.height * 0.92));
    r.setAttribute('style', 'fill:var(--yellow);mix-blend-mode:multiply');
    text.parentNode?.insertBefore(r, text);
  });
}

export const Film: React.FC<{ withAudio?: boolean }> = ({ withAudio }) => {
  const ready = useFonts();
  const frame = useCurrentFrame();
  const sheet = sheetAt(frame);
  const ref = useRef<HTMLDivElement>(null);
  const html = sheetMarkup(sheet);
  useLayoutEffect(() => { if (ready) fitHighlights(ref.current); }, [html, ready]);
  return (
    <AbsoluteFill className="sheet" style={{ backgroundColor: 'var(--paper)' }}>
      {sheet.balls.map((b) => <BallSlotView key={b.key} slot={b} />)}
      <div ref={ref} style={{ position: 'absolute', inset: 0, mixBlendMode: 'multiply' }} dangerouslySetInnerHTML={{ __html: html }} />
      {withAudio ? <Audio src={staticFile('score.wav')} /> : null}
    </AbsoluteFill>
  );
};
