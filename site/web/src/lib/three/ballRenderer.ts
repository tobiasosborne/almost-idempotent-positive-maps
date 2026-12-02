/**
 * The thin three.js renderer for the 3D ball described by site/core/ball3d.ts. Loaded lazily (the
 * component imports this module dynamically), so the page's first paint never waits for three.js.
 *
 * Printing model: the canvas is cleared to white and every solid multiplies the framebuffer by
 * mix(1, ink, coverage), i.e. blend = dst · src. Multiplication is commutative, so no depth sorting is
 * needed; the canvas itself is composited onto the paper with mix-blend-mode: multiply, exactly like
 * the SVG marks. Each convex solid is drawn once per covered pixel (front faces only), so a solid's
 * coverage is uniform: no lighting, no gradient. The pink shell (once minus twice) uses the stencil
 * buffer: twice writes the mask, once prints outside it.
 *
 * Inks come from the CSS custom properties of tokens.css, read at run time and passed as uniforms;
 * there is no colour in this file. Rendering is deterministic: render(scene) draws that scene and
 * nothing else; nothing runs on a clock.
 */
import {
	AddEquation, BackSide, CustomBlending, DstColorFactor, FrontSide, GLSL3, Group, Matrix4, Mesh, NotEqualStencilFunc,
	AlwaysStencilFunc, KeepStencilOp, OrthographicCamera, RawShaderMaterial, ReplaceStencilOp, Scene, SphereGeometry,
	WebGLRenderer, ZeroFactor
} from 'three';
import type { Ball3D, Solid } from '../../../../core/index.ts';

export type InkValues = {
	ink: number[]; pink: number[]; green: number[]; cyan: number[]; yellow: number[]; paper: number[];
	'a-cyan': number; 'a-pink': number;
};

/** Parse a CSS colour of the form #rrggbb or rgb(r, g, b) into [0, 1]³ (sRGB, as the page blends). */
function parseColour(s: string): number[] {
	s = s.trim();
	const hex = s.match(/^#([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})$/i);
	if (hex) return [1, 2, 3].map((i) => parseInt(hex[i], 16) / 255);
	const rgb = s.match(/rgba?\(([^)]+)\)/);
	if (rgb) return rgb[1].split(/[ ,]+/).slice(0, 3).map((x) => Number(x) / 255);
	throw new Error(`ballRenderer: cannot read colour “${s}”`);
}

/** The token values, read from the computed style of an element (tokens.css must be loaded). */
export function readInks(el: Element): InkValues {
	const cs = getComputedStyle(el);
	const v = (n: string) => cs.getPropertyValue(`--${n}`);
	return {
		ink: parseColour(v('ink')), pink: parseColour(v('pink')), green: parseColour(v('green')),
		cyan: parseColour(v('cyan')), yellow: parseColour(v('yellow')), paper: parseColour(v('paper')),
		'a-cyan': Number(v('a-cyan')), 'a-pink': Number(v('a-pink'))
	};
}

const VERT = /* glsl */ `
in vec3 position;
uniform mat4 modelViewMatrix;
uniform mat4 projectionMatrix;
out vec3 vObj;
void main() {
	vObj = position;            // the point of the unit ball this surface point is the image of
	gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
}`;

const FRAG = /* glsl */ `
precision highp float;
in vec3 vObj;
uniform vec3 uInk;
uniform float uCov;
uniform int uScreen;       // 0 flat, 1 perforation in the ball's (x, y), 2 halftone of |z|
uniform float uPitch;      // perforation pitch, Bloch units
uniform float uHole;       // hole radius, Bloch units
uniform float uCellPx;     // halftone cell, device pixels
out vec4 fragColor;
void main() {
	float a = uCov;
	if (uScreen == 1) {
		vec2 f = (fract(vObj.xy / uPitch + 0.5) - 0.5) * uPitch;
		float d = length(f);
		float w = max(fwidth(d), 1e-5);
		a *= smoothstep(uHole - w, uHole + w, d);          // paper inside the hole
	} else if (uScreen == 2) {
		vec2 f = fract(gl_FragCoord.xy / uCellPx) - 0.5;
		float r = sqrt(abs(vObj.z) / 3.14159265);           // dot area = |z| of the cell
		float d = length(f);
		float w = 0.75 / uCellPx;
		a = (1.0 - smoothstep(r - w, r + w, d)) * min(1.0, uCov * 2.2);
	}
	fragColor = vec4(mix(vec3(1.0), uInk, a), 1.0);
}`;

export type BallRenderer = {
	/** Draw the scene at the canvas's CSS width (height follows the box's aspect). */
	render(scene: Ball3D, inks: InkValues, cssWidth: number): void;
	/** Render the scene at a given pixel width and return the canvas pixels as a PNG blob. */
	stillCanvas(scene: Ball3D, inks: InkValues, pxWidth: number): Promise<Blob>;
	dispose(): void;
};

/** Create a renderer on a canvas, or null when WebGL 2 is not available. */
export function createBallRenderer(canvas: HTMLCanvasElement): BallRenderer | null {
	let gl: WebGLRenderer;
	try {
		gl = new WebGLRenderer({ canvas, antialias: true, stencil: true, alpha: false, preserveDrawingBuffer: true, powerPreference: 'low-power' });
	} catch {
		return null;
	}
	gl.autoClear = true;
	gl.setClearColor(0xffffff, 1);
	const sphere = new SphereGeometry(1, 128, 96);

	function material(s: Solid, inks: InkValues, pxPerUnit: number): RawShaderMaterial {
		const cov = typeof s.coverage === 'number' ? s.coverage : inks[s.coverage];
		const screen = s.screen.kind === 'perforation' ? 1 : s.screen.kind === 'halftone-z' ? 2 : 0;
		const m = new RawShaderMaterial({
			glslVersion: GLSL3,
			vertexShader: VERT,
			fragmentShader: FRAG,
			uniforms: {
				uInk: { value: inks[s.ink] },
				uCov: { value: cov },
				uScreen: { value: screen },
				uPitch: { value: s.screen.kind === 'perforation' ? s.screen.pitch : 1 },
				uHole: { value: s.screen.kind === 'perforation' ? s.screen.holeRadius : 0 },
				uCellPx: { value: s.screen.kind === 'halftone-z' ? s.screen.cell * pxPerUnit : 1 }
			},
			blending: CustomBlending,
			blendEquation: AddEquation,
			blendSrc: DstColorFactor,
			blendDst: ZeroFactor,
			depthTest: false,
			depthWrite: false,
			transparent: true
		});
		const det = s.M[0][0] * (s.M[1][1] * s.M[2][2] - s.M[1][2] * s.M[2][1]) - s.M[0][1] * (s.M[1][0] * s.M[2][2] - s.M[1][2] * s.M[2][0]) + s.M[0][2] * (s.M[1][0] * s.M[2][1] - s.M[1][1] * s.M[2][0]);
		m.side = det < 0 ? BackSide : FrontSide; // a reflection turns the front faces away
		if (s.use === 'mask') {
			m.colorWrite = false;
			m.stencilWrite = true;
			m.stencilFunc = AlwaysStencilFunc;
			m.stencilRef = 1;
			m.stencilZPass = ReplaceStencilOp;
		} else if (s.use === 'print-outside-mask') {
			m.stencilWrite = true;
			m.stencilFunc = NotEqualStencilFunc;
			m.stencilRef = 1;
			m.stencilFail = KeepStencilOp;
			m.stencilZFail = KeepStencilOp;
			m.stencilZPass = KeepStencilOp;
		}
		return m;
	}

	function draw(sc: Ball3D, inks: InkValues, pxW: number, ratio: number) {
		const { box } = sc;
		const pxH = Math.round((pxW * box.height) / box.width);
		gl.setPixelRatio(ratio);
		gl.setSize(pxW, pxH, false);
		const R = box.R;
		const cam = new OrthographicCamera(-box.cx / R, (box.width - box.cx) / R, box.cy / R, -(box.height - box.cy) / R, 0.1, 10);
		cam.position.set(0, 0, 5);
		cam.lookAt(0, 0, 0);
		const scene = new Scene();
		const world = new Group();
		const [r, u, d] = sc.basis;
		world.matrixAutoUpdate = false;
		world.matrix.set(r[0], r[1], r[2], 0, u[0], u[1], u[2], 0, d[0], d[1], d[2], 0, 0, 0, 0, 1);
		scene.add(world);
		const pxPerUnit = (pxW * ratio) / box.width;
		const mats: RawShaderMaterial[] = [];
		sc.solids.forEach((s, i) => {
			const mat = material(s, inks, pxPerUnit);
			mats.push(mat);
			const mesh = new Mesh(sphere, mat);
			mesh.matrixAutoUpdate = false;
			const M = s.M;
			mesh.matrix = new Matrix4().set(M[0][0], M[0][1], M[0][2], 0, M[1][0], M[1][1], M[1][2], 0, M[2][0], M[2][1], M[2][2], 0, 0, 0, 0, 1);
			mesh.renderOrder = s.use === 'mask' ? -1 : i;
			mesh.frustumCulled = false;
			world.add(mesh);
		});
		gl.clear(true, true, true);
		gl.render(scene, cam);
		mats.forEach((m) => m.dispose());
	}

	return {
		render(sc, inks, cssWidth) {
			draw(sc, inks, cssWidth, Math.min(2, globalThis.devicePixelRatio || 1));
		},
		stillCanvas(sc, inks, pxWidth) {
			draw(sc, inks, pxWidth, 1);
			return new Promise((res, rej) => canvas.toBlob((b) => (b ? res(b) : rej(new Error('toBlob failed'))), 'image/png'));
		},
		dispose() {
			sphere.dispose();
			gl.dispose();
		}
	};
}
