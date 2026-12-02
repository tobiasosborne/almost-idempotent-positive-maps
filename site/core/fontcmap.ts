/**
 * The characters a TrueType or OpenType font file covers, read from its `cmap` table (formats 4 and
 * 12). Used by tests to check that every character printed in a given face has a glyph in it or in
 * its stated fallback. No dependencies.
 */
export function cmapCodepoints(buf: Uint8Array): Set<number> {
  const dv = new DataView(buf.buffer, buf.byteOffset, buf.byteLength);
  const numTables = dv.getUint16(4);
  let cmap = -1;
  for (let i = 0; i < numTables; i++) {
    const rec = 12 + 16 * i;
    const tag = String.fromCharCode(buf[rec], buf[rec + 1], buf[rec + 2], buf[rec + 3]);
    if (tag === 'cmap') cmap = dv.getUint32(rec + 8);
  }
  if (cmap < 0) throw new Error('font has no cmap table');
  const out = new Set<number>();
  const n = dv.getUint16(cmap + 2);
  for (let i = 0; i < n; i++) {
    const platform = dv.getUint16(cmap + 4 + 8 * i), encoding = dv.getUint16(cmap + 6 + 8 * i);
    const off = cmap + dv.getUint32(cmap + 8 + 8 * i);
    if (!(platform === 3 || platform === 0)) continue;
    void encoding;
    const format = dv.getUint16(off);
    if (format === 4) {
      const segX2 = dv.getUint16(off + 6);
      const ends = off + 14, starts = ends + segX2 + 2, deltas = starts + segX2, ranges = deltas + segX2;
      for (let s = 0; s < segX2 / 2; s++) {
        const end = dv.getUint16(ends + 2 * s), start = dv.getUint16(starts + 2 * s);
        const delta = dv.getInt16(deltas + 2 * s), ro = dv.getUint16(ranges + 2 * s);
        for (let c = start; c <= end && c !== 0xffff; c++) {
          let g: number;
          if (ro === 0) g = (c + delta) & 0xffff;
          else {
            const gi = ranges + 2 * s + ro + 2 * (c - start);
            g = dv.getUint16(gi);
            if (g !== 0) g = (g + delta) & 0xffff;
          }
          if (g !== 0) out.add(c);
        }
      }
    } else if (format === 12) {
      const groups = dv.getUint32(off + 12);
      for (let gIx = 0; gIx < groups; gIx++) {
        const p = off + 16 + 12 * gIx;
        const start = dv.getUint32(p), end = dv.getUint32(p + 4), glyph = dv.getUint32(p + 8);
        for (let c = start; c <= end; c++) if (glyph + (c - start) !== 0) out.add(c);
      }
    }
  }
  return out;
}
