// Render chosen frames as PNGs: node tools/stills.mjs out/dir 0 30 60 ...  (frames may be "a-b/step")
import { bundle } from '@remotion/bundler';
import { renderStill, selectComposition, openBrowser } from '@remotion/renderer';
import path from 'node:path';
import fs from 'node:fs';
const [dir, ...spec] = process.argv.slice(2);
fs.mkdirSync(dir, { recursive: true });
const frames = [];
for (const s of spec) {
  const m = s.match(/^(\d+)-(\d+)\/(\d+)$/);
  if (m) for (let f = +m[1]; f <= +m[2]; f += +m[3]) frames.push(f);
  else frames.push(+s);
}
const serveUrl = await bundle({
  entryPoint: path.resolve('src/index.ts'),
  webpackOverride: (c) => ({ ...c, resolve: { ...c.resolve, modules: [path.resolve('node_modules'), 'node_modules'] } }),
});
const browser = await openBrowser('chrome', { chromiumOptions: { gl: 'angle-egl' } });
const composition = await selectComposition({ serveUrl, id: 'Silent', puppeteerInstance: browser });
for (const frame of frames) {
  if (frame >= composition.durationInFrames) continue;
  const output = path.join(dir, `f${String(frame).padStart(5, '0')}.png`);
  await renderStill({ composition, serveUrl, output, frame, puppeteerInstance: browser, imageFormat: 'png' });
  process.stdout.write(`${frame} `);
}
await browser.close({ silent: true });
console.log('done');
