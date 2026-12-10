-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Lean
/-!
# Simprocs
A simproc is a program that `simp` calls on matching subterms. `reduceDouble` turns `double k`,
for a numeral `k`, into the numeral `2 * k`, and says that no proof is needed because the two
sides compute to the same number. Does `simp only [reduceDouble]` close the goal, and which
axioms does the result rest on? And on a goal where `rfl` is refused, what does the simproc add?
-/
namespace Simprocs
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

/-- info: 'Simprocs.double_21' depends on axioms: [propext] -/
#guard_msgs in
#print axioms double_21

-- A larger goal: the call sits on the other side of the sum. Does `rfl` close it?
/--
error: Tactic `rfl` failed: The left-hand side
  x + double 21
is not definitionally equal to the right-hand side
  42 + x

x : Nat
⊢ x + double 21 = 42 + x
-/
#guard_msgs in
example (x : Nat) : x + double 21 = 42 + x := by
  rfl

-- The simproc computes the numeral while `simp` also rewrites with a lemma.
theorem double_21_plus (x : Nat) : x + double 21 = 42 + x := by
  simp only [reduceDouble, Nat.add_comm]

end Simprocs
