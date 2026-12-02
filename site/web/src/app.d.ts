/** The PDF edition as last printed, or null (see vite.config.ts and site/print/build.mjs). */
declare const __EDITION__: null | {
	commit: string;
	pages: number;
	own: string;
	covers: { study: string; file: string; pages: number; kb: number; picture: string }[];
};
