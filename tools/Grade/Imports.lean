-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
import Common
import Grade.Ctx
/-!
# Grade.Imports
Check 5 (AUTHORING §8.5): every import of the graded module is allowed. An entry of one
component (`Init`, `Std`, `Mathlib`) allows every module under that root; a longer entry
(`Mathlib.Data.Nat.Prime.Basic`, the forbid-by-absence import sets of §7.8) allows exactly that
module. `Archive`, `Counterexamples` and `Lean` come only from a listed entry. Read from the
`.olean` header. Owner: GRADE builder.
-/

namespace Grade
open Lean Common

/-- Does the allow-list entry `entry` admit module `m`? -/
def importAllowed (entry : String) (m : Name) : Bool :=
  let e := entry.toName
  if e.getNumParts == 1 then m.getRoot == e else m == e

#guard importAllowed "Std" `Std.Data.HashMap
#guard importAllowed "Mathlib.Data.Nat.Prime.Basic" `Mathlib.Data.Nat.Prime.Basic
#guard !importAllowed "Mathlib.Data.Nat.Prime.Basic" `Mathlib.Data.Nat.Prime.Infinite
#guard !importAllowed "Init" `Lean.Elab

def checkImports : Check := fun c => do
  let imports := (c.graded.header.moduleData[c.gradedIdx.toNat]?.map (·.imports)).getD #[]
  let allowed := c.req.allowedImports
  let bad := imports.filter fun i => !allowed.any (importAllowed · i.module)
  if bad.isEmpty then
    return #[Finding.mk' .imports .pass s!"imports within {allowed.toList}"]
  return bad.map fun i =>
    Finding.mk' .imports .fail
      s!"`import {i.module}` is not allowed in this exercise (allowed: {", ".intercalate allowed.toList}); remove that line from the top of your file"

end Grade
