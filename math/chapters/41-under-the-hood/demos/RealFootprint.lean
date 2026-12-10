-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Analysis.Real.Sqrt
/-!
# RealFootprint
Lesson 41-03, math lens: the same arithmetic fact, `2 + 2 = 4`, in `ℕ` and in `ℝ`, and the axiom
list of each proof. Then one theorem of Mathlib's analysis. Before reading the lists, predict
which proofs use `Classical.choice`. What in the construction of `ℝ` could need it? The last
lines print footprints along that construction: the Cauchy sequences, their completion (the type
`ℝ` is built on), the addition and ring structure on `ℝ`, then its order and its field structure.
-/
namespace RealFootprint

theorem four_nat_rfl : (2 : ℕ) + 2 = 4 := rfl

theorem four_nat : (2 : ℕ) + 2 = 4 := by norm_num

theorem four_real : (2 : ℝ) + 2 = 4 := by norm_num

/-- info: 'RealFootprint.four_nat_rfl' does not depend on any axioms -/
#guard_msgs in
#print axioms four_nat_rfl

/-- info: 'RealFootprint.four_nat' depends on axioms: [propext] -/
#guard_msgs in
#print axioms four_nat

/-- info: 'RealFootprint.four_real' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms four_real

/-- info: 'Real.sqrt_nonneg' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Real.sqrt_nonneg

/-- info: 'CauSeq' depends on axioms: [propext, Quot.sound] -/
#guard_msgs in
#print axioms CauSeq

/-- info: 'CauSeq.Completion.Cauchy' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms CauSeq.Completion.Cauchy

/-- info: 'Real.instAdd' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Real.instAdd

/-- info: 'Real.commRing' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Real.commRing

/-- info: 'Real.linearOrder' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Real.linearOrder

/-- info: 'Real.instField' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms Real.instField

end RealFootprint
