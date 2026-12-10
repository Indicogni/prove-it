-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HiddenArrow
Read-the-state item 43-01-st. A teammate started a proof that subtracting one from a positive
number changes it, introduced two names (anchors `i1` and `i2`) and stopped, sure that nothing
was left to introduce. Read the state after each line, answer the questions in `ANSWERS.toml`,
then finish the proof. The file says nothing about subtraction on `Int`.
-/
namespace HiddenArrow

/-- On `Nat`, subtraction stops at zero, so `0 - 1 = 0`; for a positive `n`, `n - 1` is not `n`.
After the two `intro` lines, is there anything left to introduce? -/
theorem pred_ne_self : ∀ n > 0, n - 1 ≠ n := by
  intro n -- @at i1
  intro hn -- @at i2
  -- >>> GAP g1 (read-state): introduce what is left, then finish with arithmetic.
  intro heq
  omega
  -- <<< GAP g1

end HiddenArrow
