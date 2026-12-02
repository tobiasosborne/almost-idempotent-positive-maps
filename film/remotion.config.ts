// The film imports the drawing core and the engine from ../site directly (TypeScript with explicit
// .ts extensions). Remotion's bundler compiles .ts/.tsx anywhere; nothing else is needed but the
// image format and overwrite settings of the model film.
import { Config } from '@remotion/cli/config';

Config.setVideoImageFormat('jpeg');
Config.setOverwriteOutput(true);
Config.setEntryPoint('src/index.ts');
