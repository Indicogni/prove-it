-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# RefundHook
The chapter 11 hook: a refund service for a prepaid wallet, its promise as a theorem, and a
proof attempt that stops. Is the code wrong, the theorem wrong, or the proof? Read-only: `split`
is taught in 09-01, which the Essentials path does not take. Shown in the chapter README and in
`:::preview` folds only.
-/
namespace RefundHook

/-- Add a refund of `amount` credits to a wallet holding `balance`. The wallet may never hold
more than `cap` credits. -/
def refund (balance amount cap : Nat) : Nat :=
  if amount ≤ cap then balance + amount else cap

/-- The promise: a wallet that starts within the cap is still within it after a refund. -/
theorem refund_le_cap (balance amount cap : Nat) (h : balance ≤ cap) :
    refund balance amount cap ≤ cap := by
  unfold refund
  split <;> omega

end RefundHook
