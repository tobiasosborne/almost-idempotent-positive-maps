// The film imports the drawing core and the engine from ../site directly (TypeScript with explicit
// .ts extensions), and the page's three.js ball renderer; three resolves from film/node_modules.
// WebGL in headless Chrome needs ANGLE on EGL here (plain 'angle' finds no context on this machine; 'swangle' also works, slower).
import path from 'node:path';
import { Config } from '@remotion/cli/config';

Config.setVideoImageFormat('jpeg');
Config.setOverwriteOutput(true);
Config.setEntryPoint('src/index.ts');
Config.setChromiumOpenGlRenderer('angle-egl');
Config.overrideWebpackConfig((c) => ({
  ...c,
  resolve: { ...c.resolve, modules: [path.resolve(process.cwd(), 'node_modules'), 'node_modules'] },
}));
