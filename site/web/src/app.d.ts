/** The paper and the film as staged beside the page, or null (see vite.config.ts and site/tools/stage-also.mjs). */
declare const __ALSO__: null | {
	paper?: { file: string; pages: number; kb: number; picture: string };
	film?: { file: string; seconds: number; width: number; height: number; kb: number; picture: string };
};

/** The PDF edition as last printed, or null (see vite.config.ts and site/print/build.mjs). */
declare const __EDITION__: null | {
	commit: string;
	pages: number;
	own: string;
	covers: { study: string; file: string; pages: number; kb: number; picture: string }[];
};
