-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefundRefuted
Lesson 11-02: the refund promise of lesson 11-01, stated for every input and refuted. How many
inputs does a refutation need?
-/
namespace RefundRefuted

/-- The refund service of lesson 11-01: the wallet may never hold more than `cap` credits. -/
def refund (balance amount cap : Nat) : Nat :=
  if amount ≤ cap then balance + amount else cap

/-- The promise is false: not every wallet within the cap stays within it. -/
theorem not_refund_le_cap :
    ¬ ∀ balance amount cap : Nat, balance ≤ cap → refund balance amount cap ≤ cap := by
  intro h -- @at s1
  have hBad := h 80 50 100 (by decide) -- @at s2
  exact absurd hBad (by decide) -- @at s3

end RefundRefuted
