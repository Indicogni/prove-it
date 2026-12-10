-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# DoubleUnderscore
AI item 46-ai1: the draft of a small contribution names its evaluation lemma `coordSum__apply`,
with two underscores. Lean accepts the lemma. One of Mathlib's style linters runs on every
declaration while the file is elaborated, without being switched on. What does it say about the
name?
-/
namespace DoubleUnderscore

/-- The sum of the coordinates of a vector in `ℚ³`, a linear map to `ℚ`. -/
def coordSum : (Fin 3 → ℚ) →ₗ[ℚ] ℚ where
  toFun v := v 0 + v 1 + v 2
  map_add' v w := by
    simp only [Pi.add_apply]
    ring
  map_smul' c v := by
    simp only [Pi.smul_apply, smul_eq_mul, RingHom.id_apply]
    ring

/--
warning: The declaration 'coordSum__apply' contains '__', which does not follow the mathlib naming conventions. Consider using single underscores instead.

Note: This linter can be disabled with `set_option linter.style.nameCheck false`
-/
#guard_msgs (whitespace := lax) in
theorem coordSum__apply (v : Fin 3 → ℚ) : coordSum v = v 0 + v 1 + v 2 := rfl

end DoubleUnderscore
