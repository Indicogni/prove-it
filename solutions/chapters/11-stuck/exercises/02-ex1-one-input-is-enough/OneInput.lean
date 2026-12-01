-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OneInput
Warm-up for lesson 11-02. Two claims about natural-number arithmetic that sound like school
algebra. On `Nat`, subtraction stops at 0 and division rounds down, so both claims are false.
Refute each one with a single input.
-/
namespace OneInput

/-- "Take `b` away from `a`, add it back, and you have `a` again." -/
theorem not_sub_add_cancel : ¬ ∀ a b : Nat, a - b + b = a := by
  intro h
  -- >>> GAP g1 (warm-up): apply h to one pair a, b where the claim fails, then refute the result.
  have hBad := h 0 1
  exact absurd hBad (by decide)
  -- <<< GAP g1

/-- "Halve `n`, double the result, and you have `n` again." -/
theorem not_div_two_mul_two : ¬ ∀ n : Nat, n / 2 * 2 = n := by
  -- >>> GAP g2 (warm-up): assume the claim, apply it to one n where it fails, refute the result.
  intro h
  have hBad := h 1
  exact absurd hBad (by decide)
  -- <<< GAP g2

end OneInput
