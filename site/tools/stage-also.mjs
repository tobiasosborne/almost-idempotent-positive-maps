#!/usr/bin/env node
// site/tools/stage-also.mjs: put the paper and the film beside the page, so that it can offer them.
//
//   node site/tools/stage-also.mjs
//
// Copies paper/paper.pdf (the committed copy) and, if it has been rendered, the film
// (film/out/twice-is-almost-once.mp4, which is not committed) to site/web/static/also/, makes a
// small picture of each (the paper's first page; the film's poster, film/stills/poster.png), and
// writes also.json with what was measured: pages, seconds, sizes. site/web/vite.config.ts reads
// that list; without it (a fresh clone) the page offers neither. static/also/ is not committed.
// Needs pdfinfo and pdftoppm (poppler) and, for the film, ffprobe and ffmpeg.

import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', '..');
const OUT = path.join(ROOT, 'site', 'web', 'static', 'also');
const PAPER = path.join(ROOT, 'paper', 'paper.pdf');
const FILM = path.join(ROOT, 'film', 'out', 'twice-is-almost-once.mp4');
const POSTER = path.join(ROOT, 'film', 'stills', 'poster.png');
const kb = (f) => Math.round(fs.statSync(f).size / 1024);
const run = (cmd, args) => execFileSync(cmd, args, { encoding: 'utf8' });

fs.rmSync(OUT, { recursive: true, force: true });
fs.mkdirSync(OUT, { recursive: true });
const also = {};

if (!fs.existsSync(PAPER)) throw new Error('stage-also: paper/paper.pdf is missing');
{
	const pages = Number(run('pdfinfo', [PAPER]).match(/^Pages:\s+(\d+)/m)?.[1]);
	if (!pages) throw new Error('stage-also: pdfinfo gave no page count for the paper');
	fs.copyFileSync(PAPER, path.join(OUT, 'almost-idempotent-positive-maps.pdf'));
	run('pdftoppm', ['-f', '1', '-l', '1', '-scale-to-x', '420', '-scale-to-y', '-1', '-jpeg', '-jpegopt', 'quality=84', '-singlefile', PAPER, path.join(OUT, 'paper')]);
	also.paper = { file: 'almost-idempotent-positive-maps.pdf', pages, kb: kb(PAPER), picture: 'paper.jpg' };
}

if (fs.existsSync(FILM)) {
	const probe = JSON.parse(run('ffprobe', ['-v', 'error', '-select_streams', 'v:0', '-show_entries', 'stream=width,height:format=duration', '-of', 'json', FILM]));
	const seconds = Math.round(Number(probe.format.duration));
	const { width, height } = probe.streams[0];
	fs.copyFileSync(FILM, path.join(OUT, 'twice-is-almost-once.mp4'));
	run('ffmpeg', ['-v', 'error', '-y', '-i', POSTER, '-vf', 'scale=1280:-2', '-q:v', '3', path.join(OUT, 'film.jpg')]);
	also.film = { file: 'twice-is-almost-once.mp4', seconds, width, height, kb: kb(FILM), picture: 'film.jpg' };
} else {
	console.warn('stage-also: no film at film/out/twice-is-almost-once.mp4; the page will not offer it');
}

fs.writeFileSync(path.join(OUT, 'also.json'), JSON.stringify(also, null, 1));
console.log(`stage-also: ${Object.entries(also).map(([k, v]) => `${k} ${v.kb} kB`).join(', ')} → ${path.relative(process.cwd(), OUT)}/`);
