/**
 * The statements plate of section 6: the block "Statements" of site/content/06-theorems.md, set as
 * mathematics without changing a character of it. Only presentation changes:
 * - `**Head.**` at the start of a paragraph becomes the clause's head;
 * - a line of the source that begins with a norm bar ‖ or with "(1 −" is a display line, split into
 *   one formula per line at "; " (keeping the semicolon) or at ", ‖" (keeping the comma);
 * - the formula for P is taken out of its sentence and displayed, with ½ as a stacked fraction;
 * - ₛₐ becomes a subscript, runs of superscript digits and ^(…) become <sup>.
 * `plateText` undoes all of it, and a test checks that the plate reads back exactly as the source.
 */

const esc = (s: string) => s.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

const SUPS = '⁻⁰¹²³⁴⁵⁶⁷⁸⁹';
const PLAIN = '−0123456789';
const supToPlain = (s: string) => s.split('').map((c) => PLAIN[SUPS.indexOf(c)] ?? c).join('');
const plainToSup = (s: string) => s.split('').map((c) => SUPS[PLAIN.indexOf(c)] ?? c).join('');

/** The formula for P, exactly as the source writes it. */
export const P_FORMULA = 'P = ½[I + (2Φ − I)(I − 4(Φ − Φ²))^(−1/2)]';

/** Inline mathematics: sub- and superscripts as markup, ½ as a stacked fraction where asked. */
export function mathInline(s: string, stackHalf = false): string {
  let h = esc(s);
  h = h.replace(/ₛₐ/g, '<sub>sa</sub>');
  h = h.replace(/\^\(([^()]*)\)/g, '<sup class="pw">$1</sup>');
  h = h.replace(new RegExp(`[${SUPS}]+`, 'g'), (m) => `<sup>${supToPlain(m)}</sup>`);
  if (stackHalf) h = h.replace(/½/g, '<span class="frac"><span>1</span><span>2</span></span>');
  return h;
}

export type Clause = { head: string; parts: ({ kind: 'text'; html: string } | { kind: 'display'; lines: string[] })[] };

function splitDisplay(line: string): string[] {
  if (line.includes('; ')) return line.split(/(?<=;) /);
  if (line.includes(', ‖')) return line.split(/(?<=,) (?=‖)/);
  return [line];
}

/** The clauses of the Statements block (raw Markdown of that section, without its heading). */
export function statementClauses(block: string): Clause[] {
  const paras = block.split(/\n\s*\n/).map((p) => p.split('\n').map((l) => l.trim()).filter(Boolean)).filter((p) => p.length);
  return paras.map((lines) => {
    const first = lines[0].match(/^\*\*(.+?)\*\*\s*(.*)$/);
    if (!first) throw new Error('plate: a clause must begin with **Head.**');
    const head = first[1];
    const body = [first[2], ...lines.slice(1)];
    const parts: Clause['parts'] = [];
    let text: string[] = [];
    const flushText = () => { if (text.length) parts.push({ kind: 'text', html: mathInline(text.join(' ')) }); text = []; };
    for (const line of body) {
      if (/^(‖|\(1 −)/.test(line)) {
        flushText();
        parts.push({ kind: 'display', lines: splitDisplay(line).map((l) => mathInline(l)) });
        continue;
      }
      const i = line.indexOf(P_FORMULA);
      if (i >= 0) {
        // the punctuation right after the formula stays with it, as in a displayed equation
        const after = line.slice(i + P_FORMULA.length);
        const punct = after.match(/^[,.;]?/)![0];
        text.push(line.slice(0, i).trimEnd());
        flushText();
        parts.push({ kind: 'display', lines: [mathInline(P_FORMULA + punct, true)] });
        text.push(after.slice(punct.length).trimStart());
        continue;
      }
      text.push(line);
    }
    flushText();
    return { head, parts };
  });
}

/** The plain text a reader gets back from the plate (markup undone), for the exactness test. */
export function plateText(clauses: Clause[]): string {
  const un = (h: string) => h
    .replace(/<span class="frac"><span>1<\/span><span>2<\/span><\/span>/g, '½')
    .replace(/<sub>sa<\/sub>/g, 'ₛₐ')
    .replace(/<sup class="pw">([^<]*)<\/sup>/g, '^($1)')
    .replace(/<sup>([^<]*)<\/sup>/g, (_, x: string) => plainToSup(x))
    .replace(/&lt;/g, '<').replace(/&gt;/g, '>').replace(/&amp;/g, '&');
  return clauses.map((c) => `**${c.head}** ` + c.parts.map((p) => (p.kind === 'text' ? un(p.html) : p.lines.map(un).join(' '))).join(' ')).join('\n\n');
}

/** The source text normalised the same way (whitespace only). */
export function normaliseSource(block: string): string {
  return block.split(/\n\s*\n/).map((p) => p.split('\n').map((l) => l.trim()).filter(Boolean).join(' ')).filter(Boolean).join('\n\n');
}

export const normaliseSpaces = (s: string) => s.split('\n\n').map((p) => p.replace(/\s+/g, ' ').replace(/ ([,.;:])/g, '$1').trim()).join('\n\n');
