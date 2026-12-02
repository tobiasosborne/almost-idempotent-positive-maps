// Builds site/data/proofmap.json: the lemma graph of dag.md with, for each node, the headline
// result it serves (derived from the dependency graph) and its Lean counterpart, established
// only from evidence (the blueprint column of lean/ARCHITECTURE.md section 4, and node ids cited
// in docstrings and comments of lean/AlmostIdempotent/). Run: node site/tools/build-proofmap.ts

import {
  ANY_ID_RE, LEAN_DIR_REL, ROOT, exists, fail, git, idRegex, lastCommitTouching, leanFiles,
  moduleName, parseDag, readRepo, requireClean, scanLean, statusClass, writeJson,
} from "./lib/repo.ts";
import type { DagRow, LeanDecl } from "./lib/repo.ts";
import { readFileSync } from "node:fs";
import { createHash } from "node:crypto";
import { join } from "node:path";

for (const p of ["dag.md", "lean/ARCHITECTURE.md", LEAN_DIR_REL]) requireClean(p);

const rows = parseDag();
const ids = new Set(rows.map((r) => r.id));
const byId = new Map(rows.map((r) => [r.id, r] as [string, DagRow]));

// ------------------------------------------------------------------------------------------
// 1. Dependencies

type Edge = { from: string; to: string; kind: "explicit" | "wildcard" | "alias"; text: string; inCycle?: boolean };
type Unresolved = { node: string; text: string; reason: string };

const edges: Edge[] = [];
const external: Record<string, string[]> = {};
const unresolved: Unresolved[] = [];

/** Split on commas that are not inside parentheses. */
function splitTop(s: string): string[] {
  const out: string[] = [];
  let depth = 0, cur = "";
  for (const ch of s) {
    if (ch === "(") depth++;
    if (ch === ")") depth--;
    if (ch === "," && depth === 0) { out.push(cur.trim()); cur = ""; continue; }
    cur += ch;
  }
  if (cur.trim()) out.push(cur.trim());
  return out;
}

// The bare token "N2" in a dependency cell names the second theorem. It is resolved to the node
// that the Lean statement of `n2` cites (Main.lean docstring: "N2; node `t2-effective`"); the
// N3 rows that use it are on the effective chain (lean/ARCHITECTURE.md, preamble).
const N2_ALIAS_TARGET = "t2-effective";

for (const r of rows) {
  external[r.id] = [];
  const raw = r.dependsOnRaw.trim();
  if (raw === "—" || raw === "-" || raw === "") continue;
  for (const piece of splitTop(raw)) {
    const found: string[] = [];
    for (const id of ids) if (id !== r.id && idRegex(id).test(piece)) found.push(id);
    // a piece "x (… y …)" whose head is an id: all ids in it are dependencies (qualifiers kept)
    const wild = /(?<![A-Za-z0-9-])((?:n1|s|t2|t3)(?:-[A-Za-z0-9]+)*)-\*/.exec(piece);
    if (wild) {
      const prefix = wild[1] + "-";
      const matched = [...ids].filter((x) => x.startsWith(prefix) && x !== r.id);
      for (const t of matched) if (!found.includes(t)) edges.push({ from: r.id, to: t, kind: "wildcard", text: piece });
      if (matched.length === 0) unresolved.push({ node: r.id, text: piece, reason: "wildcard matches no node" });
    }
    for (const t of found.sort()) edges.push({ from: r.id, to: t, kind: "explicit", text: piece });
    if (found.length === 0 && !wild) {
      if (/^N2$/.test(piece)) edges.push({ from: r.id, to: N2_ALIAS_TARGET, kind: "alias", text: piece });
      else if (/reset/i.test(piece)) unresolved.push({ node: r.id, text: piece, reason: "names a group of nodes without ids; not resolved" });
      else external[r.id].push(piece);
    }
  }
}
// self-references (e.g. "this node's ⟨1⟩5") are excluded above; dedupe edges
{
  const seen = new Set<string>();
  for (let i = edges.length - 1; i >= 0; i--) {
    const k = `${edges[i].from}>${edges[i].to}`;
    if (seen.has(k)) edges.splice(i, 1); else seen.add(k);
  }
  edges.sort((a, b) => a.from.localeCompare(b.from) || a.to.localeCompare(b.to));
}

// ------------------------------------------------------------------------------------------
// 2. Cycles (Tarjan SCC)

function sccs(nodes: string[], es: Edge[]): string[][] {
  const adj = new Map<string, string[]>(nodes.map((n) => [n, []]));
  for (const e of es) adj.get(e.from)!.push(e.to);
  let index = 0;
  const idx = new Map<string, number>(), low = new Map<string, number>(), on = new Set<string>();
  const st: string[] = [], out: string[][] = [];
  const visit = (v: string) => {
    idx.set(v, index); low.set(v, index); index++; st.push(v); on.add(v);
    for (const w of adj.get(v)!) {
      if (!idx.has(w)) { visit(w); low.set(v, Math.min(low.get(v)!, low.get(w)!)); }
      else if (on.has(w)) low.set(v, Math.min(low.get(v)!, idx.get(w)!));
    }
    if (low.get(v) === idx.get(v)) {
      const comp: string[] = [];
      let w: string;
      do { w = st.pop()!; on.delete(w); comp.push(w); } while (w !== v);
      if (comp.length > 1) out.push(comp.sort());
    }
  };
  for (const v of nodes) if (!idx.has(v)) visit(v);
  return out.sort((a, b) => a[0].localeCompare(b[0]));
}
const allIds = rows.map((r) => r.id);
const cycles = sccs(allIds, edges);
for (const comp of cycles) for (const e of edges) if (comp.includes(e.from) && comp.includes(e.to)) e.inCycle = true;
const stepLevelDeclared = edges.filter((e) => /step-level acyclic/.test(e.text));
const cyclesWithoutDeclared = sccs(allIds, edges.filter((e) => !stepLevelDeclared.includes(e)));

// ------------------------------------------------------------------------------------------
// 3. Lean scan

const files = leanFiles();
type Mention = { file: string; line: number; where: "declaration-docstring" | "module-docstring" | "other-docstring" | "comment"; decl: LeanDecl | null };
const mentions = new Map<string, Mention[]>(allIds.map((i) => [i, []]));
const unknownIds = new Map<string, Set<string>>();
const codeMentions: Array<{ id: string; file: string }> = [];
const declsByFull = new Map<string, { decl: LeanDecl; file: string }>();
const scans = new Map<string, ReturnType<typeof scanLean>>();

for (const f of files) {
  const src = readFileSync(join(ROOT, f), "utf8");
  const sc = scanLean(src);
  scans.set(f, sc);
  for (const d of sc.decls) if (d.fullName) declsByFull.set(d.fullName, { decl: d, file: f });
  const docOwner = new Map(sc.decls.filter((d) => d.docstring).map((d) => [d.docstring!, d]));
  for (const cm of sc.comments) {
    const lines = cm.text.split("\n");
    lines.forEach((ltext, k) => {
      for (const m of ltext.matchAll(ANY_ID_RE)) {
        const tok = m[0];
        if (!ids.has(tok)) {
          if (!unknownIds.has(tok)) unknownIds.set(tok, new Set());
          unknownIds.get(tok)!.add(f);
          continue;
        }
        const owner = docOwner.get(cm) ?? null;
        const where: Mention["where"] = cm.kind === "docstring" ? (owner ? "declaration-docstring" : "other-docstring")
          : cm.kind === "module-docstring" ? "module-docstring" : "comment";
        mentions.get(tok)!.push({ file: f, line: cm.startLine + k, where, decl: owner });
      }
    });
  }
  for (const m of sc.code.matchAll(ANY_ID_RE)) if (ids.has(m[0])) codeMentions.push({ id: m[0], file: f });
}

// Module-docstring bullets of the form "* `Decl.name`: … node(s) `id` …" link that one
// declaration to the cited nodes (used by Main.lean). Bullets naming several declarations are
// not used for declaration links (the module link still stands).
type BulletLink = { id: string; decl: LeanDecl; file: string; line: number };
const bulletLinks: BulletLink[] = [];
for (const [f, sc] of scans) {
  for (const cm of sc.comments) {
    if (cm.kind !== "module-docstring") continue;
    const lines = cm.text.split("\n");
    let cur: { start: number; text: string } | null = null;
    const flush = () => {
      if (!cur) return;
      const head = /^\*\s+`([^`]+)`\s*:/.exec(cur.text);
      if (head) {
        const target = declsByFull.get(head[1]);
        if (target && target.file === f) {
          for (const id of ids) if (idRegex(id).test(cur.text)) bulletLinks.push({ id, decl: target.decl, file: f, line: cur.start });
        }
      }
      cur = null;
    };
    lines.forEach((l, k) => {
      if (/^\*\s/.test(l)) { flush(); cur = { start: cm.startLine + k, text: l }; }
      else if (cur && /^\s+\S/.test(l)) cur.text += " " + l.trim();
      else flush();
    });
    flush();
  }
}

// ------------------------------------------------------------------------------------------
// 4. Architecture table (lean/ARCHITECTURE.md, section 4)

type ArchRow = { layer: string; directories: string[]; content: string; blueprint: string; explicitIds: string[]; wildcards: string[]; missingPaths: string[] };
const arch: ArchRow[] = [];
{
  const text = readRepo("lean/ARCHITECTURE.md");
  const sec = /## 4\. Layers and module map\n([\s\S]*?)\n## /.exec(text);
  if (!sec) fail("lean/ARCHITECTURE.md: section 4 not found");
  for (const l of sec[1].split("\n")) {
    if (!l.startsWith("|")) continue;
    const c = l.split("|").slice(1, -1).map((x) => x.trim());
    if (c[0] === "Layer" || /^-+$/.test(c[0])) continue;
    const dirs = [...c[1].matchAll(/`([^`]+)`/g)].map((m) => m[1]);
    const toks = [...c[3].matchAll(/`([^`]+)`/g)].map((m) => m[1]);
    const explicitIds = toks.filter((t) => ids.has(t));
    const wildcards = toks.filter((t) => t.endsWith("-*"));
    const unknown = toks.filter((t) => !ids.has(t) && !t.endsWith("-*"));
    if (unknown.length) fail(`ARCHITECTURE.md blueprint names unknown node(s): ${unknown.join(", ")}`);
    const paths = dirs.map((d) => d.replace(/\/$/, ""));
    const missingPaths = paths.filter((d) => !exists(`${LEAN_DIR_REL}/${d}`) && !exists(`${LEAN_DIR_REL}/${d}.lean`));
    arch.push({ layer: c[0], directories: paths, content: c[2], blueprint: c[3], explicitIds, wildcards, missingPaths });
  }
  if (arch.length === 0) fail("ARCHITECTURE.md: module map table empty");
}

// ------------------------------------------------------------------------------------------
// 5. Headlines: the eight theorems of Main.lean; their root nodes are the node ids their own
// docstrings (or their Main.lean module-docstring bullet) cite.

const MAIN = `${LEAN_DIR_REL}/Main.lean`;
type HeadlineCfg = { key: string; title: string; decls: string[]; closure: "transitive" | "root-only"; extraRoots: Array<{ id: string; evidence: string }>; note?: string };
const HEADLINES: HeadlineCfg[] = [
  { key: "first-theorem", title: "First theorem (N1): the range of an almost-idempotent map is an approximate Jordan algebra", decls: ["AlmostIdempotent.n1"], closure: "transitive",
    extraRoots: [{ id: "n1-sharp", evidence: "dag.md section heading 'N1 — PROVED (ε ≤ 485η, optimal rate)' and summary.tex 'The order η cannot be improved'; this optimality is not formalised in Lean (summary.tex, section 'Machine-checked proofs')" }] },
  { key: "second-theorem", title: "Second theorem (N2): structure of approximate JB-algebras", decls: ["AlmostIdempotent.n2"], closure: "transitive", extraRoots: [] },
  { key: "third-theorem", title: "Third theorem (N3): factorisation through a JB-algebra at the linear rate", decls: ["AlmostIdempotent.n3"], closure: "transitive",
    extraRoots: [{ id: "t3-albert-effective", evidence: "nodes/t3-albert-effective.tex, statement: it supplies the explicit threshold 10^-1108 that AlmostIdempotent.n3 states (lean/AlmostIdempotent/Main.lean), using t3-theorem and t3-linear-general; dag.md records it as using those nodes, not as used by them" }] },
  { key: "lower-bound", title: "Lower bound for the third theorem: error at least ‖Φ²−Φ‖/8", decls: ["AlmostIdempotent.n3_lower_bound", "AlmostIdempotent.n3_lower_bound_abstract"], closure: "root-only", extraRoots: [],
    note: "The lower bound is one part of its node; dag.md records dependencies per node, not per part, so only the node itself is marked as serving the lower bound." },
  { key: "side-result", title: "Side result: almost-idempotent maps with no exact positive idempotent nearby", decls: ["AlmostIdempotent.side_spin", "AlmostIdempotent.side_simplex"], closure: "transitive", extraRoots: [] },
  { key: "model-laws", title: "Supporting theorem: the model algebras satisfy the JB-algebra laws", decls: ["AlmostIdempotent.jbModel_laws"], closure: "transitive", extraRoots: [],
    note: "No node of dag.md is cited for this theorem; it checks definitions of the dictionary." },
];

const headlines = HEADLINES.map((h) => {
  const roots: Array<{ id: string; evidence: string }> = [];
  for (const dn of h.decls) {
    const d = declsByFull.get(dn);
    if (!d || d.file !== MAIN) fail(`headline declaration ${dn} not found in ${MAIN}`);
    const cited = new Set<string>();
    if (d.decl.docstring) for (const id of ids) if (idRegex(id).test(d.decl.docstring.text)) cited.add(id);
    for (const b of bulletLinks) if (b.decl === d.decl) cited.add(b.id);
    for (const id of [...cited].sort()) if (!roots.some((r) => r.id === id)) roots.push({ id, evidence: `${MAIN}: docstring of ${dn} (or its bullet in the module docstring) cites this node` });
  }
  for (const r of h.extraRoots) {
    if (!ids.has(r.id)) fail(`headline root ${r.id} is not a dag.md node`);
    roots.push(r);
  }
  return { key: h.key, title: h.title, leanDeclarations: h.decls, closure: h.closure, roots, ...(h.note ? { note: h.note } : {}) };
});

// reachability over explicit and alias edges; wildcard edges reported separately
const depsOf = (useWildcard: boolean) => {
  const m = new Map<string, string[]>(allIds.map((i) => [i, []]));
  for (const e of edges) if (useWildcard || e.kind !== "wildcard") m.get(e.from)!.push(e.to);
  return m;
};
const reach = (start: string[], adj: Map<string, string[]>) => {
  const seen = new Set<string>(start), q = [...start];
  while (q.length) for (const w of adj.get(q.pop()!)!) if (!seen.has(w)) { seen.add(w); q.push(w); }
  return seen;
};
const strict = depsOf(false), loose = depsOf(true);
const serves = new Map<string, string[]>(allIds.map((i) => [i, []]));
const servesWild = new Map<string, string[]>(allIds.map((i) => [i, []]));
for (const h of headlines) {
  const rootIds = h.roots.map((r) => r.id);
  const a = h.closure === "root-only" ? new Set(rootIds) : reach(rootIds, strict);
  const b = h.closure === "root-only" ? new Set(rootIds) : reach(rootIds, loose);
  for (const v of a) serves.get(v)!.push(h.key);
  for (const v of b) if (!a.has(v)) servesWild.get(v)!.push(h.key);
}

// ------------------------------------------------------------------------------------------
// 6. Labels

const labels: Record<string, string> = JSON.parse(readRepo("site/data/node-labels.json")).labels;
for (const id of allIds) {
  const l = labels[id];
  if (!l) fail(`site/data/node-labels.json: no label for ${id}`);
  if (l.trim().split(/\s+/).length > 8) fail(`label for ${id} has more than eight words`);
  if (ANY_ID_RE.test(l)) fail(`label for ${id} contains a node id`);
  ANY_ID_RE.lastIndex = 0;
}
for (const k of Object.keys(labels)) if (!ids.has(k)) fail(`site/data/node-labels.json: label for unknown node ${k}`);

// ------------------------------------------------------------------------------------------
// 7. Nodes

const leanCitesById = (id: string) => mentions.get(id)!;
const nodes = rows.map((r) => {
  let nodeFile: string | null = exists(`nodes/${r.id}.tex`) ? `nodes/${r.id}.tex` : null;
  if (!nodeFile) {
    const m = [...(r.statusRaw + " " + r.statementRaw).matchAll(/nodes\/[\w.-]+\.tex/g)].map((x) => x[0]).find((p) => exists(p));
    if (m) nodeFile = m;
  }
  const notes = [...new Set([...(r.statusRaw + " " + r.statementRaw + " " + r.dependsOnRaw).matchAll(/explore\/[\w.-]+\.md/g)].map((x) => x[0]))].sort();

  const archLinks = arch.filter((a) => a.explicitIds.includes(r.id)).map((a) => ({
    evidence: "architecture-table", layer: a.layer, paths: a.directories.map((d) => `${LEAN_DIR_REL}/${d}`), blueprintCell: a.blueprint,
  }));
  const archWildcardHints = arch.filter((a) => a.wildcards.some((w) => r.id.startsWith(w.slice(0, -1)))).map((a) => ({
    layer: a.layer, paths: a.directories.map((d) => `${LEAN_DIR_REL}/${d}`), blueprintCell: a.blueprint,
  }));

  const ms = leanCitesById(r.id);
  const modMap = new Map<string, { file: string; module: string; evidence: Set<string>; lines: number[] }>();
  for (const m of ms) {
    if (!modMap.has(m.file)) modMap.set(m.file, { file: m.file, module: moduleName(m.file), evidence: new Set(), lines: [] });
    const e = modMap.get(m.file)!;
    e.evidence.add(m.where === "comment" ? "comment" : "docstring");
    e.lines.push(m.line);
  }
  const modules = [...modMap.values()].sort((a, b) => a.file.localeCompare(b.file)).map((e) => ({
    file: e.file, module: e.module, evidence: [...e.evidence].sort(), citedOnLines: [...new Set(e.lines)].sort((a, b) => a - b),
  }));

  const declMap = new Map<string, { name: string; keyword: string; file: string; line: number; evidence: string; citation: string }>();
  for (const m of ms) {
    if (m.where !== "declaration-docstring" || !m.decl) continue;
    const key = `${m.file}:${m.decl.line}`;
    if (declMap.has(key)) continue;
    const first = m.decl.docstring!.text.replace(/^\/--\s*/, "").replace(/\s*-\/$/, "").split("\n").map((x) => x.trim()).join(" ");
    declMap.set(key, {
      name: m.decl.fullName ?? `(anonymous ${m.decl.keyword})`, keyword: m.decl.keyword, file: m.file, line: m.decl.line,
      evidence: "docstring", citation: first.length > 240 ? first.slice(0, 237) + "..." : first,
    });
  }
  for (const b of bulletLinks.filter((x) => x.id === r.id)) {
    const key = `${b.file}:${b.decl.line}`;
    if (!declMap.has(key)) declMap.set(key, { name: b.decl.fullName!, keyword: b.decl.keyword, file: b.file, line: b.decl.line, evidence: "docstring", citation: `module docstring bullet, line ${b.line}` });
  }
  const declarations = [...declMap.values()].sort((a, b) => a.file.localeCompare(b.file) || a.line - b.line);
  const headlineDecls = declarations.filter((d) => d.file === MAIN).map((d) => d.name);

  const evidence = [...new Set([...archLinks.map((a) => a.evidence), ...modules.flatMap((m) => m.evidence)])].sort();
  return {
    id: r.id,
    label: labels[r.id],
    statement: r.statement,
    planStep: r.planStep,
    dagSection: r.section,
    dependsOn: edges.filter((e) => e.from === r.id && e.kind !== "wildcard").map((e) => e.to),
    dependsOnViaWildcard: edges.filter((e) => e.from === r.id && e.kind === "wildcard").map((e) => e.to),
    dependsOnRaw: r.dependsOnRaw,
    externalInputs: external[r.id],
    status: statusClass(r.statusRaw),
    statusRaw: r.statusRaw,
    prover: r.prover,
    serves: serves.get(r.id)!,
    servesOnlyViaWildcardDependencies: servesWild.get(r.id)!,
    nodeFile,
    notes,
    lean: {
      established: evidence.length > 0,
      evidence: evidence.length ? evidence : ["none found"],
      headlineTheorems: headlineDecls,
      architecture: archLinks,
      architectureWildcardOnly: archLinks.length === 0 ? archWildcardHints : [],
      modules,
      declarations,
    },
    dagLine: r.line,
  };
});

// ------------------------------------------------------------------------------------------
// 8. Checks and inconsistencies (computed ones; see README for those found by reading)

const missingTargets = edges.filter((e) => !ids.has(e.to));
const headlineChecks = headlines.map((h) => ({
  key: h.key, roots: h.roots.map((r) => r.id),
  allRootsAreNodes: h.roots.every((r) => ids.has(r.id)),
  rootsAccepted: h.roots.every((r) => byId.get(r.id) && statusClass(byId.get(r.id)!.statusRaw) === "accepted"),
  reachableNodes: allIds.filter((i) => serves.get(i)!.includes(h.key)).length,
}));
for (const h of headlineChecks) if (h.key !== "model-laws" && h.roots.length === 0) fail(`headline ${h.key} has no root node`);
const nodeFilesWithoutRow: string[] = [];
{
  const listed = new Set(nodes.map((n) => n.nodeFile).filter(Boolean) as string[]);
  for (const f of readdir("nodes")) if (/\.tex$/.test(f) && !["main.tex", "macros.tex"].includes(f) && !listed.has(`nodes/${f}`)) nodeFilesWithoutRow.push(`nodes/${f}`);
}
function readdir(rel: string): string[] {
  return git(["ls-files", "--", rel]).split("\n").filter(Boolean).map((p) => p.slice(rel.length + 1)).filter((p) => !p.includes("/")).sort();
}

const unknownList = [...unknownIds.entries()].map(([id, fs]) => ({ id, files: [...fs].sort(), hasNodeFile: exists(`nodes/${id}.tex`) })).sort((a, b) => a.id.localeCompare(b.id));

const out = {
  description: "Lemma graph of dag.md with the headline result each node serves and its Lean counterpart, established from evidence only. Generated by site/tools/build-proofmap.ts; do not edit by hand (labels live in node-labels.json).",
  sources: {
    "dag.md": lastCommitTouching("dag.md"),
    "lean/ARCHITECTURE.md": lastCommitTouching("lean/ARCHITECTURE.md"),
    [LEAN_DIR_REL]: lastCommitTouching(LEAN_DIR_REL),
    "site/data/node-labels.json (sha256 of content)": createHash("sha256").update(readRepo("site/data/node-labels.json")).digest("hex"),
  },
  rules: {
    status: "Status class from the leading words of the status column of dag.md: accepted, rejected, off path → off-path, superseded, draft, explored, open, input. statusRaw keeps the full text. Only 'accepted' means proved (and reviewed).",
    dependencies: "Column 'depends on' split on top-level commas. A piece naming node ids gives an explicit edge to each id (qualifiers in parentheses kept in edges[].text). 'x-*' gives wildcard edges to every node with that prefix. The bare token 'N2' is an alias edge to t2-effective (the node the Lean statement of n2 cites). Pieces naming groups ('B-reset', 'B-reset nodes') are left unresolved. Everything else is an external input (literature, dictionary).",
    serves: "A node serves a headline if it is reachable from one of the headline's root nodes along explicit and alias edges (for the lower bound: the root node only). Wildcard-only reachability is listed separately and is weaker evidence.",
    leanCounterpart: "A link exists only with evidence: 'architecture-table' (the node id is named explicitly in the Blueprint column of lean/ARCHITECTURE.md section 4; a wildcard such as n1-* does not count and is listed under architectureWildcardOnly), 'docstring' (a /-- -/ or /-! -/ docstring in the file names the node id), 'comment' (a -- or /- -/ comment names it). A declaration is listed when its own docstring names the node id (usually citing a step); this means the declaration formalises part of the node, not necessarily the whole node. 'none found' means no such evidence.",
  },
  headlines,
  nodes,
  edges,
  checks: {
    nodeCount: nodes.length,
    edgeCount: edges.length,
    edgesToMissingNodes: missingTargets.map((e) => `${e.from} -> ${e.to}`),
    unresolvedDependencyText: unresolved,
    cycles,
    edgesDeclaredStepLevelAcyclicInDag: stepLevelDeclared.map((e) => `${e.from} -> ${e.to}`),
    cyclesAfterRemovingDeclaredStepLevelEdges: cyclesWithoutDeclared,
    headlines: headlineChecks,
    nodesWithLeanCounterpart: nodes.filter((n) => n.lean.established).length,
    nodesWithoutLeanCounterpart: nodes.filter((n) => !n.lean.established).length,
    acceptedNodesServingAHeadlineWithoutLeanCounterpart: nodes.filter((n) => n.status === "accepted" && n.serves.length && !n.lean.established).map((n) => n.id),
    nodeIdsInLeanCodeOutsideComments: codeMentions,
    idLikeTokensInLeanCommentsWithoutDagRow: unknownList,
    nodeFilesWithoutDagRow: nodeFilesWithoutRow,
    dagRowsWithoutNodeFile: nodes.filter((n) => !n.nodeFile).map((n) => n.id),
    architectureRowsWithMissingPaths: arch.filter((a) => a.missingPaths.length).map((a) => ({ layer: a.layer, missing: a.missingPaths })),
  },
};

writeJson("proofmap.json", out);
process.stdout.write(`proofmap.json: ${nodes.length} nodes, ${edges.length} edges, ${out.checks.nodesWithLeanCounterpart} with Lean counterpart, ${cycles.length} cycle(s)\n`);
