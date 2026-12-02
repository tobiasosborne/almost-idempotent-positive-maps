import adapter from '@sveltejs/adapter-static';
import { sveltekit } from '@sveltejs/kit/vite';
import { defineConfig } from 'vite';
import path from 'node:path';

/** site/: the page reads ../core, ../engine, ../design and ../content at build time. */
const SITE = path.resolve(process.cwd(), '..');

export default defineConfig({
	plugins: [
		sveltekit({
			compilerOptions: { runes: true },
			adapter: adapter({ pages: 'build', assets: 'build', fallback: undefined, strict: true }),
			paths: { relative: true },
			prerender: { entries: ['*'] },
			version: { name: 'twice' }
		})
	],
	server: { fs: { allow: [SITE] } }
});
