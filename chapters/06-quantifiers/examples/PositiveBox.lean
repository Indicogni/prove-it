-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PositiveBox
`∃ x > 0, P x` is shorthand. What does one `obtain` pattern hand you when it opens such a box?
`P` is any property of natural numbers.
-/
namespace PositiveBox

/-- If some positive number has `P`, then not every positive number lacks `P`. How many names
does the pattern need, and what is each one a proof of? -/
theorem positive_witness (P : Nat → Prop) (h : ∃ x > 0, P x) : ¬ ∀ x, x > 0 → ¬ P x := by
  intro hall -- @at s1 -- @safe
  obtain ⟨x, hx0, hx⟩ := h -- @at s2 -- @safe
  exact hall x hx0 hx -- @at s3 -- @safe

end PositiveBox
