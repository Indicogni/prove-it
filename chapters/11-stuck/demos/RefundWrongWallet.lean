-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefundWrongWallet
Lesson 11-02: the refutation of the refund promise, applied to a wallet that keeps the promise
(balance 80, amount 10, cap 100). Which line fails, and what does `decide` report?
-/
namespace RefundWrongWallet

/-- The refund service of lesson 11-01: the wallet may never hold more than `cap` credits. -/
def refund (balance amount cap : Nat) : Nat :=
  if amount ≤ cap then balance + amount else cap

/-- The refutation with an input where the promise holds. -/
theorem not_refund_le_cap :
    ¬ ∀ balance amount cap : Nat, balance ≤ cap → refund balance amount cap ≤ cap := by
  intro h
  have hBad := h 80 10 100 (by decide)
  exact absurd hBad (by decide)

end RefundWrongWallet
