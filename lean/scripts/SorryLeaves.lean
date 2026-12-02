import AlmostIdempotent.Main
-- Lists, for each headline theorem not yet on the three standard axioms, the declarations it
-- reaches whose own body contains `sorry` (run: scripts/lake.sh env lean scripts/SorryLeaves.lean).
open Lean Meta Elab Command

/-- constants reachable from `c` that directly mention sorryAx -/
partial def sorryLeaves (root : Name) : CoreM (Array Name) := do
  let env ← getEnv
  let mut visited : NameSet := {}
  let mut stack := #[root]
  let mut out := #[]
  while h : stack.size > 0 do
    let c := stack.back
    stack := stack.pop
    if visited.contains c then continue
    visited := visited.insert c
    let some ci := env.find? c | continue
    let consts := ci.type.getUsedConstants ++ ((ci.value? (allowOpaque := true)).map (·.getUsedConstants) |>.getD #[])
    if consts.contains ``sorryAx then out := out.push c
    for d in consts do
      if !visited.contains d then stack := stack.push d
  return out

elab "#sorry_leaves " id:ident : command => do
  let n := id.getId
  let ls ← liftCoreM (sorryLeaves n)
  let env ← getEnv
  let mods := ls.map fun l => (l, (env.getModuleIdxFor? l).map fun i => env.header.moduleNames[i.toNat]!)
  logInfo m!"{n}: {mods.size} sorry leaves\n{mods.toList.map fun (l, m) => m!"{l}  [{m}]\n"}"

#sorry_leaves AlmostIdempotent.n2
#sorry_leaves AlmostIdempotent.n3
#sorry_leaves AlmostIdempotent.n3_lower_bound
#sorry_leaves AlmostIdempotent.side_spin
#sorry_leaves AlmostIdempotent.jbModel_laws
