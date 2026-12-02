// Shared helpers for the site data scripts: repository paths, git, dag.md parsing, a Lean
// comment scanner. Plain TypeScript with erasable syntax only (run by Node 24 directly).

import { execFileSync } from "node:child_process";
import { readFileSync, writeFileSync, mkdirSync, existsSync } from "node:fs";
import { dirname, join, resolve } from "node:path";
import { fileURLToPath } from "node:url";

export const ROOT: string = resolve(dirname(fileURLToPath(import.meta.url)), "..", "..", "..");
export const DATA_DIR: string = join(ROOT, "site", "data");
export const LEAN_DIR_REL = "lean/AlmostIdempotent";

export function fail(msg: string): never {
  process.stderr.write(`ERROR: ${msg}\n`);
  process.exit(1);
}

export function git(args: string[]): string {
  return execFileSync("git", args, { cwd: ROOT, encoding: "utf8", maxBuffer: 1 << 28 });
}

/** The last commit that changed `path` (stable across unrelated commits, unlike HEAD). */
export function lastCommitTouching(path: string): string {
  const h = git(["log", "-1", "--format=%H", "--", path]).trim();
  if (!h) fail(`no commit touches ${path}`);
  return h;
}

/** Fail loudly if `path` has uncommitted changes, so data never describes an unrecorded state. */
export function requireClean(path: string): void {
  const s = git(["status", "--porcelain", "--untracked-files=all", "--", path]).trim();
  if (s) fail(`${path} has uncommitted or untracked changes; commit them first:\n${s}`);
}

export function readRepo(rel: string): string {
  return readFileSync(join(ROOT, rel), "utf8");
}

export function exists(rel: string): boolean {
  return existsSync(join(ROOT, rel));
}

/** Deterministic JSON output (2-space indent, trailing newline). */
export function writeJson(name: string, value: unknown): void {
  mkdirSync(DATA_DIR, { recursive: true });
  writeFileSync(join(DATA_DIR, name), JSON.stringify(value, null, 2) + "\n");
}

/** Tracked .lean files under lean/AlmostIdempotent, sorted. */
export function leanFiles(): string[] {
  return git(["ls-files", "--", `${LEAN_DIR_REL}/**.lean`, `${LEAN_DIR_REL}/*.lean`])
    .split("\n").filter((f) => f.endsWith(".lean"))
    .filter((f, i, a) => a.indexOf(f) === i).sort();
}

// ---------------------------------------------------------------------------------------------
// dag.md

export type DagRow = {
  id: string;
  section: string;          // the bold heading row above it, verbatim without the asterisks
  statementRaw: string;     // column 2 verbatim
  planStep: string | null;  // leading "[...]" of column 2, if any
  statement: string;        // column 2 without the plan step
  dependsOnRaw: string;     // column 3 verbatim
  statusRaw: string;        // column 4 verbatim
  prover: string;           // column 5 verbatim
  line: number;             // 1-based line in dag.md
};

/** Split a markdown table row on unescaped pipes. */
function splitRow(line: string): string[] {
  const cells: string[] = [];
  let cur = "";
  for (let i = 0; i < line.length; i++) {
    const c = line[i];
    if (c === "\\" && line[i + 1] === "|") { cur += "|"; i++; continue; }
    if (c === "|") { cells.push(cur.trim()); cur = ""; continue; }
    cur += c;
  }
  cells.push(cur.trim());
  // drop the empty cells produced by the leading and trailing pipe
  return cells.slice(1, cells.length - 1);
}

export function parseDag(): DagRow[] {
  const lines = readRepo("dag.md").split("\n");
  const rows: DagRow[] = [];
  let section = "";
  let inTable = false;
  lines.forEach((line, idx) => {
    if (!line.startsWith("|")) { inTable = false; return; }
    const cells = splitRow(line);
    if (cells[0] === "id") { inTable = true; return; }
    if (/^-+$/.test(cells[0] ?? "")) return;
    if (!inTable) return;
    if (cells[0].startsWith("**")) { section = cells[0].replace(/\*\*/g, "").trim(); return; }
    if (cells.length !== 5) fail(`dag.md line ${idx + 1}: expected 5 cells, got ${cells.length}`);
    const [id, stmt, deps, status, prover] = cells;
    if (!/^[a-z0-9]+(-[A-Za-z0-9]+)+$/.test(id)) fail(`dag.md line ${idx + 1}: odd node id "${id}"`);
    const m = /^\[([^\]]*)\]\s*/.exec(stmt);
    rows.push({
      id, section, statementRaw: stmt,
      planStep: m ? m[1] : null,
      statement: m ? stmt.slice(m[0].length) : stmt,
      dependsOnRaw: deps, statusRaw: status, prover, line: idx + 1,
    });
  });
  const seen = new Set<string>();
  for (const r of rows) {
    if (seen.has(r.id)) fail(`dag.md: duplicate node id ${r.id}`);
    seen.add(r.id);
  }
  if (rows.length === 0) fail("dag.md: no node rows parsed");
  return rows;
}

/**
 * Status classes, decided by the leading words of the status column (first rule that matches):
 *   "accepted"          → accepted
 *   "rejected"          → rejected
 *   "off path"          → off-path      (dropped from the route; may hold a draft)
 *   "superseded"        → superseded
 *   "draft"             → draft         (proof written, not reviewed)
 *   "explored"          → explored      (exploration or counterexample search, no theorem claimed)
 *   "open"              → open
 *   "input"             → input
 */
export const STATUS_RULES: Array<[RegExp, string]> = [
  [/^accepted\b/i, "accepted"],
  [/^rejected\b/i, "rejected"],
  [/^off path\b/i, "off-path"],
  [/^superseded\b/i, "superseded"],
  [/^draft\b/i, "draft"],
  [/^explored\b/i, "explored"],
  [/^open\b/i, "open"],
  [/^input\b/i, "input"],
];

export function statusClass(raw: string): string {
  for (const [re, cls] of STATUS_RULES) if (re.test(raw.trim())) return cls;
  fail(`unclassifiable status "${raw}"`);
}

// ---------------------------------------------------------------------------------------------
// Node ids in free text

/** Regex for a given node id as a whole token (not part of a longer hyphenated id). */
export function idRegex(id: string, flags = "g"): RegExp {
  const esc = id.replace(/[.*+?^${}()|[\]\\]/g, "\\$&");
  return new RegExp(`(?<![A-Za-z0-9-])${esc}(?![A-Za-z0-9-])`, flags);
}

/** Any token shaped like a node id (prefix n1, s, t2, t3). */
export const ANY_ID_RE = /(?<![A-Za-z0-9-])(?:n1|s|t2|t3)-[A-Za-z0-9-]*[A-Za-z0-9](?![A-Za-z0-9-])/g;

// ---------------------------------------------------------------------------------------------
// Lean scanner: comments, docstrings, declarations, namespaces

export type LeanComment = {
  kind: "module-docstring" | "docstring" | "block-comment" | "line-comment";
  startLine: number; endLine: number; text: string; endOffset: number;
};

export type LeanDecl = {
  keyword: string; name: string | null; fullName: string | null; isPrivate: boolean;
  line: number; docstring: LeanComment | null;
};

export type LeanScan = { comments: LeanComment[]; decls: LeanDecl[]; code: string };

const DECL_KW = "theorem|lemma|def|abbrev|structure|class|instance|inductive|opaque|axiom|example|irreducible_def";
const MODIFIERS = "private|protected|noncomputable|nonrec|partial|unsafe|public|meta";
const DECL_RE = new RegExp(
  `^(?:(?:${MODIFIERS})\\s+)*(?:@\\[[^\\]]*\\]\\s*)*(?:(?:${MODIFIERS})\\s+)*(${DECL_KW})\\b(?:\\s+(?!:)([^\\s(:{\\[⦃]+))?`, "u");

/**
 * Scan a Lean file. Handles nested block comments, line comments, string and char literals.
 * `code` is the source with every comment replaced by spaces (newlines kept).
 */
export function scanLean(src: string): LeanScan {
  const comments: LeanComment[] = [];
  const codeChars = src.split("");
  let i = 0, line = 1;
  const n = src.length;
  const blank = (a: number, b: number) => { for (let k = a; k < b; k++) if (codeChars[k] !== "\n") codeChars[k] = " "; };
  while (i < n) {
    const c = src[i];
    if (c === "\n") { line++; i++; continue; }
    if (c === '"') { // string literal
      i++;
      while (i < n && src[i] !== '"') { if (src[i] === "\\") i++; else if (src[i] === "\n") line++; i++; }
      i++; continue;
    }
    if (c === "-" && src[i + 1] === "-") {
      const start = i, startLine = line;
      while (i < n && src[i] !== "\n") i++;
      comments.push({ kind: "line-comment", startLine, endLine: startLine, text: src.slice(start + 2, i), endOffset: i });
      blank(start, i); continue;
    }
    if (c === "/" && src[i + 1] === "-") {
      const start = i, startLine = line;
      const kind: LeanComment["kind"] = src[i + 2] === "!" ? "module-docstring" : src[i + 2] === "-" ? "docstring" : "block-comment";
      let depth = 1; i += 2;
      while (i < n && depth > 0) {
        if (src[i] === "/" && src[i + 1] === "-") { depth++; i += 2; continue; }
        if (src[i] === "-" && src[i + 1] === "/") { depth--; i += 2; continue; }
        if (src[i] === "\n") line++;
        i++;
      }
      if (depth > 0) fail("unterminated block comment");
      comments.push({ kind, startLine, endLine: line, text: src.slice(start, i), endOffset: i });
      blank(start, i); continue;
    }
    i++;
  }
  const code = codeChars.join("");

  // Namespace tracking over comment-free code.
  type Scope = { kind: "namespace" | "section"; name: string };
  const stack: Scope[] = [];
  const nsAtLine: string[] = [""];
  const codeLines = code.split("\n");
  codeLines.forEach((l, idx) => {
    const t = l.trim();
    let m: RegExpExecArray | null;
    if ((m = /^namespace\s+(\S+)/.exec(t))) stack.push({ kind: "namespace", name: m[1] });
    else if ((m = /^(?:@\[[^\]]*\]\s*)?(?:public\s+|noncomputable\s+)*section(?:\s+(\S+))?\s*$/.exec(t))) stack.push({ kind: "section", name: m[1] ?? "" });
    else if ((m = /^end(?:\s+(\S+))?\s*$/.exec(t))) stack.pop();
    nsAtLine[idx + 1] = stack.filter((s) => s.kind === "namespace").map((s) => s.name).join(".");
  });

  // Declarations: every line of comment-free code that starts with a declaration keyword
  // (after modifiers and attributes).
  const decls: LeanDecl[] = [];
  const declAtLine = new Map<number, LeanDecl>();
  codeLines.forEach((l, idx) => {
    const t = l.trim();
    const m = DECL_RE.exec(t);
    if (!m) return;
    const ln = idx + 1;
    const kw = m[1];
    let name = m[2] ?? null;
    if (kw === "example") name = null;
    if (kw === "instance" && name && /^(?:where|:=)/.test(name)) name = null;
    const ns = nsAtLine[ln] ?? "";
    let full: string | null = null;
    if (name) full = name.startsWith("_root_.") ? name.slice(7) : ns ? `${ns}.${name}` : name;
    const d: LeanDecl = { keyword: kw, name, fullName: full,
      isPrivate: /\bprivate\b/.test(t.slice(0, m.index + m[0].length)), line: ln, docstring: null };
    decls.push(d);
    declAtLine.set(ln, d);
  });
  // Attach each docstring to the declaration that follows it (only whitespace and attributes
  // between). A docstring followed by anything else (a structure field, a constructor) stays
  // unattached.
  const lineAt = new Int32Array(n + 1);
  for (let k = 0, c = 1; k <= n; k++) { lineAt[k] = c; if (src[k] === "\n") c++; }
  const lineOf = (off: number) => lineAt[Math.min(off, n)];
  for (const cm of comments) {
    if (cm.kind !== "docstring") continue;
    let p = cm.endOffset;
    for (;;) {
      while (p < n && /\s/.test(code[p])) p++;
      if (code.startsWith("@[", p)) {
        let depth = 0;
        for (; p < n; p++) { if (code[p] === "[") depth++; else if (code[p] === "]") { depth--; if (depth === 0) { p++; break; } } }
        continue;
      }
      break;
    }
    const d = declAtLine.get(lineOf(p));
    if (d && !d.docstring) d.docstring = cm;
  }
  return { comments, decls, code };
}

/** Lean module name of a file path under lean/. */
export function moduleName(file: string): string {
  return file.replace(/^lean\//, "").replace(/\.lean$/, "").split("/").join(".");
}
