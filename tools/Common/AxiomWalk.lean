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
A constant that cannot be found is reported as `<name>.<missing>`. Each constant is read from the
kernel's environment first: after the kernel refuses a theorem or definition, Lean's error recovery
adds it to the kernel as an axiom while the elaborator keeps the refused value, and `#print axioms`
reports the axiom (open-44-05-hidden-kernel-wording; `.prove-out/scratch/arbiter/lean/KR3.lean`). -/
partial def axiomsOf (env : Environment) (root : Name) : Array Name := Id.run do
  let kenv := env.toKernelEnv
  let mut seen : NameSet := {}
  let mut todo : Array Name := #[root]
  let mut out : Array Name := #[]
  while h : todo.size > 0 do
    let n := todo.back
    todo := todo.pop
    if seen.contains n then continue
    seen := seen.insert n
    match (kenv.find? n).orElse fun _ => env.find? n with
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

/-- A constant that Lean's error recovery added (`addDecl`'s `addAsAxiom`): the kernel holds an
axiom where the elaborator holds a theorem, definition or opaque constant. Meaningful in the
worker's environment only; an environment read from an `.olean` holds the kernel's view alone. -/
def recoveredAxiom (env : Environment) (n : Name) : Bool :=
  (env.toKernelEnv.find? n).any (· matches .axiomInfo _) &&
    (env.find? n).any fun ci => ci matches .thmInfo _ | .defnInfo _ | .opaqueInfo _

/-- Is this axiom one of the native-code axioms (`native_decide`, `decide +native`, §8.5 check 9)?
Used only to word the message: allow-lists are by exact name, and names are forgeable. -/
def isNativeAxiom (n : Name) : Bool :=
  n.components.contains `_native || n == `Lean.ofReduceBool || n == `Lean.trustCompiler

end Common
