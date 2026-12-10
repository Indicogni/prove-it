-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Tactic.IrreducibleDef
import Mathlib.Data.Nat.Notation
/-!
# IrreducibleDefTri
Lesson 42-02, math lens: Mathlib's `irreducible_def` seals a definition and generates its defining
equation as a lemma. What is that lemma called, what does it say, and which proofs of a closed
fact still go through, including `unfold` and a check by the kernel?
-/
namespace IrreducibleDefTri

/-- The `n`-th triangular number by the closed form, sealed. -/
irreducible_def tri (n : ℕ) : ℕ := n * (n + 1) / 2

/--
info: IrreducibleDefTri.tri_def (n : ℕ) : tri n = n * (n + 1) / 2
-/
#guard_msgs in
#check tri_def

/--
error: Tactic `rfl` failed: The left-hand side
  tri 4
is not definitionally equal to the right-hand side
  10

⊢ tri 4 = 10
-/
#guard_msgs in
example : tri 4 = 10 := by
  rfl

/--
error: Tactic `rfl` failed: The left-hand side
  wrapped✝.1 4
is not definitionally equal to the right-hand side
  10

⊢ wrapped✝.1 4 = 10
-/
#guard_msgs in
example : tri 4 = 10 := by
  unfold tri
  rfl

/--
error: Tactic `decide` failed to reduce
  @decide (tri 4 = 10) (instDecidableEqNat (tri 4) 10)
to `true` or `false`.

Reduction got stuck at
  (tri 4).beq 10
-/
#guard_msgs in
example : tri 4 = 10 := by
  decide +kernel

/-- Through the generated lemma. -/
example : tri 4 = 10 := by
  rw [tri_def]

end IrreducibleDefTri
