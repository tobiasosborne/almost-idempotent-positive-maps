// Checks the generated data against the repository. Exits non-zero on any failure.
// Run after the three build scripts: node site/tools/check-data.ts

import { DATA_DIR, readRepo } from "./lib/repo.ts";
import { readFileSync } from "node:fs";
import { join } from "node:path";

const load = (f: string) => JSON.parse(readFileSync(join(DATA_DIR, f), "utf8"));
const pm = load("proofmap.json"), ex = load("lean-excerpts.json"), ct = load("counts.json");
const problems: string[] = [];
const ok = (cond: boolean, msg: string) => { if (!cond) problems.push(msg); else process.stdout.write(`ok   ${msg}\n`); };

const ids = new Set<string>(pm.nodes.map((n: { id: string }) => n.id));
ok(pm.edges.every((e: { from: string; to: string }) => ids.has(e.from) && ids.has(e.to)), "every dependency edge names an existing node");
ok(pm.checks.edgesToMissingNodes.length === 0, "no edge to a missing node");
const cyc = JSON.stringify(pm.checks.cycles);
ok(pm.checks.cycles.length === 0 || cyc === JSON.stringify([["t2-albert-reset-structural", "t2-reset-bijective"], ["t2-approx-hurwitz", "t2-effective"]]),
  `node-level cycles are only the two known step-level ones: ${cyc}`);
for (const h of pm.checks.headlines) {
  if (h.key === "model-laws") continue;
  ok(h.roots.length > 0 && h.allRootsAreNodes && h.rootsAccepted && h.reachableNodes > 0, `headline ${h.key} has accepted root node(s) ${h.roots.join(", ")}`);
}
for (const n of pm.nodes) {
  if (n.lean.headlineTheorems.length) ok(n.status === "accepted", `${n.id} is linked to a headline theorem and is accepted`);
}
ok(ct.nodesByStatus.total === pm.nodes.length, "counts.json and proofmap.json agree on the number of nodes");

const main = readRepo(ex.theorems[0].file).split("\n");
for (const t of ex.theorems) {
  const a = main.slice(t.firstLine - 1, t.lastLine);
  a[a.length - 1] = a[a.length - 1].replace(/\s*:=\s*$/, "");
  ok(a.join("\n") === t.text && main[t.theoremLine - 1].startsWith(`theorem ${t.name.split(".").pop()}`), `excerpt ${t.name} matches lines ${t.firstLine}-${t.lastLine} of the current file`);
}
const st = readRepo(ex.printAxioms.file).split("\n");
ok(st.slice(ex.printAxioms.firstLine - 1, ex.printAxioms.lastLine).join("\n") === ex.printAxioms.text, "axioms block matches lean/STATUS.md");

if (problems.length) {
  for (const p of problems) process.stderr.write(`FAIL ${p}\n`);
  process.exit(1);
}
process.stdout.write("all checks passed\n");
