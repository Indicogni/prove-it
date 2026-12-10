-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BoundsContract
The contract of 43-05-ex2: the clamp of chapter 00 and its upper bound, stated with the library's
own `≤` on `Int`. The proof is left as `sorry` on purpose: a contract fixes statements, not proofs.
-/
namespace BoundsContract

/-- The clamp of chapter 00: below `lo` gives `lo`, above `hi` gives `hi`, otherwise `x`. -/
def clamp (lo hi x : Int) : Int := if x < lo then lo else if hi < x then hi else x

/-- The clamp never exceeds the upper end, when the range is not empty. -/
theorem clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi := by
  sorry

end BoundsContract
