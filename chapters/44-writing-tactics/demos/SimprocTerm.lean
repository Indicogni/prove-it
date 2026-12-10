-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# SimprocTerm
`reduceDouble` from `Simprocs`, and the proof term that `simp only [reduceDouble]` builds for
`double 21 = 42`. Where in that term is the simproc's step? What must the kernel compute to
accept it, and where does the axiom of the theorem come from?
-/
namespace SimprocTerm
open Lean Meta

/-- Twice a number. -/
def double (n : Nat) : Nat := n + n

/-- `double k` for a numeral `k` becomes the numeral `2 * k`; anything else is left alone. -/
simproc reduceDouble (double _) := fun e => do
  if e.isAppOfArity ``double 1 then
    match e.appArg!.nat? with
    | some k => return Simp.Step.done { expr := mkNatLit (2 * k) }
    | none => return Simp.Step.continue
  else
    return Simp.Step.continue

theorem double_21 : double 21 = 42 := by
  simp only [reduceDouble]

-- The term the kernel checks.
/--
info: theorem SimprocTerm.double_21 : double 21 = 42 :=
of_eq_true (eq_self 42)
-/
#guard_msgs in
#print double_21

-- The lemma `simp` closes an equation with, and what it rests on.
/--
info: theorem eq_self.{u_1} : ∀ {α : Sort u_1} (a : α), (a = a) = True :=
fun {α} a => eq_true rfl
-/
#guard_msgs in
#print eq_self

/-- info: 'eq_self' depends on axioms: [propext] -/
#guard_msgs in
#print axioms eq_self

end SimprocTerm
