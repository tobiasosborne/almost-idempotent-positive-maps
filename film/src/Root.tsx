import { Composition } from 'remotion';
import { Film } from './Film.tsx';
import { TOTAL } from './timeline.ts';
import { FPS, W, H } from './lib/grid.ts';

export const RemotionRoot: React.FC = () => (
  <>
    <Composition id="TwiceIsAlmostOnce" component={Film} durationInFrames={TOTAL} fps={FPS} width={W} height={H} defaultProps={{ withAudio: true }} />
    <Composition id="Silent" component={Film} durationInFrames={TOTAL} fps={FPS} width={W} height={H} defaultProps={{ withAudio: false }} />
  </>
);
