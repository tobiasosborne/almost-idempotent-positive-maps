/** The five covers of the print edition, each made of the project's own data (see Cover.svelte). */
export const STUDIES = ['decls', 'holes', 'map', 'ball', 'twice'] as const;
export type Study = (typeof STUDIES)[number];

/** The print edition's fixed facts: the trim (the PicoGPT book's, so the two sit together). */
export const EDITION = {
	trim: { w: 189, h: 246 },
	/** the committed copy: the edition with the cover `cover` */
	file: 'twice-is-almost-once.pdf',
	/**
	 * The cover printed when none is asked for. The edition exists with each of the five covers
	 * (/print/?cover=<study>; site/print/build.mjs --covers), and the page deals one at random.
	 */
	cover: 'ball' as Study,
	/** where the exact statements stand: 'front' (after the contents, before the sheets) or 'after6' */
	statements: 'front' as 'front' | 'after6'
};

/** The file of the edition with a given cover. */
export const editionFile = (s: Study): string => `twice-is-almost-once-${s}.pdf`;

/** The back cover: the Lean development as a perforated form, or as its names where the form is the front. */
export const backOf = (front: Study): Study => (front === 'holes' ? 'decls' : 'holes');

export const isStudy = (s: string | null | undefined): s is Study => (STUDIES as readonly string[]).includes(s ?? '');
