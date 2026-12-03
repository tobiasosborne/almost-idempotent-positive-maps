import adapter from '@sveltejs/adapter-static';
import { sveltekit } from '@sveltejs/kit/vite';
import { defineConfig } from 'vite';
import path from 'node:path';

import fs from 'node:fs';

/** site/: the page reads ../core, ../engine, ../design and ../content at build time. */
const SITE = path.resolve(process.cwd(), '..');
/** Where the built site goes. site/print/build.mjs reads the same variable. */
const OUT = process.env.AIPM_BUILD || 'build';
/**
 * The PDF edition as last printed (site/print/build.mjs --release puts the five covers and this
 * list in static/edition/, which is not committed). Absent in a fresh clone: the page then offers
 * no PDF.
 */
const EDITION_LIST = path.resolve(process.cwd(), 'static', 'edition', 'edition.json');
const edition = fs.existsSync(EDITION_LIST) ? JSON.parse(fs.readFileSync(EDITION_LIST, 'utf8')) : null;

/**
 * The paper and the film beside the page (site/tools/stage-also.mjs puts them and this list in
 * static/also/, which is not committed). Absent in a fresh clone: the page then offers neither.
 */
const ALSO_LIST = path.resolve(process.cwd(), 'static', 'also', 'also.json');
const also = fs.existsSync(ALSO_LIST) ? JSON.parse(fs.readFileSync(ALSO_LIST, 'utf8')) : null;

export default defineConfig({
	plugins: [
		sveltekit({
			compilerOptions: { runes: true },
			adapter: adapter({ pages: OUT, assets: OUT, fallback: undefined, strict: true }),
			paths: { relative: true },
			prerender: { entries: ['*'] },
			version: { name: 'twice' }
		})
	],
	define: { __EDITION__: JSON.stringify(edition), __ALSO__: JSON.stringify(also) },
	server: { fs: { allow: [SITE] } }
});
