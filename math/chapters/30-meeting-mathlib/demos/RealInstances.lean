-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# RealInstances
Lesson 30-04: the chapter's lemma asks for six instance arguments before it takes `a` and `b`.
For the real numbers, which declaration does Lean find for each one? And when the numbers are
bare numerals, which type does Lean pick for the implicit argument `R`?
-/
namespace RealInstances

/-- info: Real.instCommSemiring -/
#guard_msgs in
#synth CommSemiring ℝ

/-- info: Real.linearOrder -/
#guard_msgs in
#synth LinearOrder ℝ

/-- info: StarOrderedRing.toExistsAddOfLE -/
#guard_msgs in
#synth ExistsAddOfLE ℝ

/-- info: Real.instIsStrictOrderedRing.toMulPosStrictMono -/
#guard_msgs in
#synth MulPosStrictMono ℝ

/-- info: IsLeftCancelAdd.addLeftReflectLE_of_addLeftReflectLT ℝ -/
#guard_msgs in
#synth AddLeftReflectLE ℝ

/-- info: IsOrderedAddMonoid.toAddLeftMono -/
#guard_msgs in
#synth AddLeftMono ℝ

/-- info: Real.instField -/
#guard_msgs in
#synth Field ℝ

/-- info: two_mul_le_add_sq 3 4 : 2 * 3 * 4 ≤ 3 ^ 2 + 4 ^ 2 -/
#guard_msgs in
#check two_mul_le_add_sq 3 4

/-- info: two_mul_le_add_sq 3 4 : 2 * 3 * 4 ≤ 3 ^ 2 + 4 ^ 2 -/
#guard_msgs in
#check two_mul_le_add_sq (R := ℝ) 3 4

example : 2 * (3 : ℕ) * 4 ≤ 3 ^ 2 + 4 ^ 2 := two_mul_le_add_sq 3 4

/--
info: Field.toSemifield
---
trace: [Meta.synthInstance] ✅️ Semifield ℝ
  [Meta.synthInstance] ✅️ new goal Semifield ℝ
    [Meta.synthInstance.instances] #[@Field.toSemifield]
  [Meta.synthInstance.apply] ✅️ apply @Field.toSemifield to Semifield ℝ
    [Meta.synthInstance.tryResolve] ✅️ Semifield ℝ ≟ Semifield ℝ
    [Meta.synthInstance] ✅️ new goal Field ℝ
      [Meta.synthInstance.instances] #[@NormedField.toField, littleWedderburn, Real.instField]
  [Meta.synthInstance.apply] ✅️ apply Real.instField to Field ℝ
    [Meta.synthInstance.tryResolve] ✅️ Field ℝ ≟ Field ℝ
    [Meta.synthInstance.answer] ✅️ Field ℝ
  [Meta.synthInstance.resume] ✅️ propagating Field ℝ to subgoal Field ℝ of Semifield ℝ
    [Meta.synthInstance.resume] size: 1
    [Meta.synthInstance.answer] ✅️ Semifield ℝ
  [Meta.synthInstance] result Field.toSemifield
-/
#guard_msgs in
set_option trace.Meta.synthInstance true in
#synth Semifield ℝ

end RealInstances
