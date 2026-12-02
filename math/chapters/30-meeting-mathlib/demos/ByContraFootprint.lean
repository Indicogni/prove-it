-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ByContraFootprint
Lesson 30-01: two proofs by contradiction with `by_contra`, one about an arbitrary proposition and
one about a comparison of natural numbers, which Lean can decide by computing. Do both rest on the
same axioms? Then two proofs, over natural numbers too, that only push a negation inward, one past
a "for all" and one past an "exists": which axioms does `push Not` bring in each?
-/
namespace ByContraFootprint

theorem of_not_not_prop (p : Prop) (h : ¬¬p) : p := by
  by_contra hp
  exact h hp

/-- info: 'ByContraFootprint.of_not_not_prop' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms of_not_not_prop

theorem le_of_not_lt_nat (a b : ℕ) (h : ¬b < a) : a ≤ b := by
  by_contra hab
  omega

/-- info: 'ByContraFootprint.le_of_not_lt_nat' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms le_of_not_lt_nat

theorem exists_ge_of_not_all_lt (h : ¬ ∀ n : ℕ, n < 5) : ∃ n : ℕ, 5 ≤ n := by
  push Not at h
  exact h

/--
info: 'ByContraFootprint.exists_ge_of_not_all_lt' depends on axioms: [propext, Classical.choice, Quot.sound]
-/
#guard_msgs in
#print axioms exists_ge_of_not_all_lt

theorem forall_not_of_not_exists (P : ℕ → Prop) (h : ¬ ∃ n, P n) : ∀ n, ¬ P n := by
  push Not at h
  exact h

/-- info: 'ByContraFootprint.forall_not_of_not_exists' depends on axioms: [propext] -/
#guard_msgs in
#print axioms forall_not_of_not_exists

end ByContraFootprint
