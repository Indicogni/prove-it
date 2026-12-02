-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# BelowFixed
Read-the-state item 32-01-st. `demos/BelowAttempt.lean` holds a teammate's `below` and a proof
that stops. Here `below` is written so that the name inside the braces is a new one; prove the
teammate's statement and one inclusion about it. Natural numbers only.
-/
namespace BelowFixed

/-- The numbers under `n`. The element inside the braces is called `m`, so `n` is the parameter. -/
def below (n : ℕ) : Set ℕ := {m | m < n}

/-- The teammate's statement, about this `below`: 3 is in `below 5`. -/
theorem three_below_five : 3 ∈ below 5 := by
  -- >>> GAP g1 (read-state): say what membership in `below 5` means, then prove it.
  change 3 < 5
  omega
  -- <<< GAP g1

/-- Every number under 5 is under 7. -/
theorem below_mono : below 5 ⊆ below 7 := by
  -- >>> GAP g2 (read-state): an inclusion; take an element and its membership first.
  intro m hm
  have h : m < 5 := hm
  change m < 7
  omega
  -- <<< GAP g2

end BelowFixed
