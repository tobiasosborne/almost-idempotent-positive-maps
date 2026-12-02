/** The print edition's fixed facts: the trim (the PicoGPT book's, so the two sit together). */
export const EDITION = {
	trim: { w: 189, h: 246 },
	file: 'twice-is-almost-once.pdf',
	/** the cover study printed (the others are rendered for comparison: /print/covers) */
	cover: 'ball' as 'decls' | 'holes' | 'map' | 'ball' | 'twice',
	/** where the exact statements stand: 'front' (after the contents, before the sheets) or 'after6' */
	/** the back cover's study */
	back: 'holes' as 'decls' | 'holes' | 'map' | 'ball' | 'twice',
	statements: 'front' as 'front' | 'after6'
};
