-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Basic.Real.Basic
import Mathlib.Tactic.Ring
import Mathlib.Tactic.FieldSimp
import Mathlib.Tactic.NormNum
import Mathlib.Tactic.Use
/-!
# TransferEvidence
Maintainer evidence for `ANSWERS.md` (not a learner file). A move that fails is shown with
`fail_if_success`. Checked by `./prove check` with `TransferEvidence.check.toml` (`expect = "pass"`).
-/
namespace TransferEvidence

/-! ## Probe 1 -/

/-- `ring` does not close the goal (`ring1` is `ring` without its `ring_nf` fallback); its normal
form is `x * y * y⁻¹ = x`, and `field_simp`, which reads `hy`, closes that. -/
example (x y : ℝ) (hy : y ≠ 0) : x / y * y = x := by
  fail_if_success ring1
  ring_nf
  guard_target = x * y * y⁻¹ = x
  field_simp

/-- Without the hypothesis the equation is false: at `y = 0` and `x = 1` the left side is 0. -/
example : ¬ ∀ x y : ℝ, x / y * y = x := by
  intro h
  have h1 := h 1 0
  norm_num at h1

/-- Division by a numeral is inside `ring`'s territory. -/
example (x : ℝ) : x / 2 * 2 = x := by ring

/-! ## Probe 2 -/

/-- `use 4` closes `3 ∣ 12`: what is left, `12 = 3 * 4`, is closed by its quick moves. -/
example : 3 ∣ 12 := by
  use 4

/-- The same quick moves do not close `3 < 4`, so there `use 4` leaves it (lesson 30-01). -/
example : ∃ n : ℕ, 3 < n := by
  use 4
  guard_target = 3 < 4
  decide

/-- `3 ∣ 12` unfolds to `∃ c, 12 = 3 * c`. -/
example : (3 ∣ 12) = ∃ c, 12 = 3 * c := rfl

end TransferEvidence
