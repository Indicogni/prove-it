-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean.Environment
/-!
# Common.AxiomWalk
The transitive axiom closure of a constant, computed by walking terms (AUTHORING §8.5 check 9),
never from the `.olean`'s precomputed axiom table, which a tampered file could falsify (R5).
Ported from the R5 prototype grader. Used by the worker (reporting) and the grader (deciding).
FROZEN.
-/

namespace Common
open Lean

/-- The name a missing constant is reported under, so every axiom check fails closed. -/
def missingConstName (n : Name) : Name := n.str "<missing>"

/-- Every axiom reachable from `root` through types, values and inductive constructors, sorted.
A constant that cannot be found is reported as `<name>.<missing>`. -/
partial def axiomsOf (env : Environment) (root : Name) : Array Name := Id.run do
  let mut seen : NameSet := {}
  let mut todo : Array Name := #[root]
  let mut out : Array Name := #[]
  while h : todo.size > 0 do
    let n := todo.back
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    match env.find? n with
    | none => out := out.push (missingConstName n)
    | some ci =>
      if let .axiomInfo _ := ci then out := out.push n
      let mut exprs := #[ci.type]
      match ci with
      | .defnInfo d   => exprs := exprs.push d.value
      | .thmInfo t    => exprs := exprs.push t.value
      | .opaqueInfo o => exprs := exprs.push o.value
      | .inductInfo i => todo := todo ++ i.ctors.toArray
      | _ => pure ()
      for e in exprs do
        todo := todo ++ e.getUsedConstants
  return out.qsort Name.lt

/-- Is this axiom one of the native-code axioms (`native_decide`, `decide +native`, §8.5 check 9)?
Used only to word the message: allow-lists are by exact name, and names are forgeable. -/
def isNativeAxiom (n : Name) : Bool :=
  n.components.contains `_native || n == `Lean.ofReduceBool || n == `Lean.trustCompiler

end Common
