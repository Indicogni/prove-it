-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UnusedHypothesisLinter
A payout rule for small claims: the amount is below 5, the amount is above 10, and the payment is
twice the amount. The theorem concludes that the payment is at most 3. It builds, but Lean prints
something. Which hypothesis does it name, and what does that tell you about the proof?
-/
namespace UnusedHypothesisLinter

theorem payout_small (amount paid : Nat) (hLow : amount < 5) (hHigh : 10 < amount)
    (hPaid : paid = 2 * amount) : paid ≤ 3 := by
  omega

end UnusedHypothesisLinter
