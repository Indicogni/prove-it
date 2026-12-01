-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LinterSilenced
The payout rule from `UnusedHypothesisLinter.lean`, twice more, with the same proof. In the first
copy the payment hypothesis has a name that starts with `_`; in the second the proof mentions it
once with `have _ := hPaid` and never uses it. Does Lean print a warning for either?
-/
namespace LinterSilenced

theorem payout_small_underscore (amount paid : Nat) (hLow : amount < 5) (hHigh : 10 < amount)
    (_hPaid : paid = 2 * amount) : paid ≤ 3 := by
  omega

theorem payout_small_have (amount paid : Nat) (hLow : amount < 5) (hHigh : 10 < amount)
    (hPaid : paid = 2 * amount) : paid ≤ 3 := by
  have _ := hPaid
  omega

end LinterSilenced
