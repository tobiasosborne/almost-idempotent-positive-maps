/**
 * Writes src/lib/slug.json: the facts the slug line prints, read from the repository, never typed.
 * - branch and commit: the checked-out HEAD (`git`);
 * - axioms: the `#print axioms` line for AlmostIdempotent.n1 in lean/STATUS.md;
 * - checked, checkedAt: the date and commit of the last end-to-end check recorded there ("CHECK PASSED (YYYY-MM-DD, <commit>)").
 * Run from site/web: `node scripts/slug.ts` (npm run build does it first).
 */
import { execSync } from 'node:child_process';
import { readFileSync, writeFileSync } from 'node:fs';
import path from 'node:path';

const root = execSync('git rev-parse --show-toplevel', { encoding: 'utf8' }).trim();
const git = (args: string) => execSync(`git ${args}`, { cwd: root, encoding: 'utf8' }).trim();
const status = readFileSync(path.join(root, 'lean', 'STATUS.md'), 'utf8');
const ax = status.match(/'AlmostIdempotent\.n1' depends on axioms: \[([^\]]*)\]/);
const checked = status.match(/CHECK PASSED \((\d{4}-\d{2}-\d{2}), ([0-9a-f]+)\)/);
if (!ax || !checked) throw new Error('slug: lean/STATUS.md no longer has the axioms line or the CHECK PASSED record');
const slug = {
	branch: git('rev-parse --abbrev-ref HEAD'),
	commit: git('rev-parse --short HEAD'),
	axioms: ax[1].split(',').map((s) => s.trim()),
	checked: checked[1],
	checkedAt: checked[2],
	source: 'lean/STATUS.md'
};
writeFileSync(new URL('../src/lib/slug.json', import.meta.url), JSON.stringify(slug, null, '\t') + '\n');
console.log(`slug: built from ${slug.commit} · Lean check recorded ${slug.checked}, ${slug.checkedAt} · ${slug.axioms.join(', ')}`);
