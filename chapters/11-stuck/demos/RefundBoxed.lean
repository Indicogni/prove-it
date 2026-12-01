-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefundBoxed
Lesson 11-02's error: the refund promise checked by `decide` for every balance, amount and cap
below 4. What does Lean report, and does the report say which input fails?
-/
namespace RefundBoxed

/-- The refund service of lesson 11-01: the wallet may never hold more than `cap` credits. -/
def refund (balance amount cap : Nat) : Nat :=
  if amount ≤ cap then balance + amount else cap

/-- The promise, for every input below 4. -/
theorem refund_le_cap_below :
    ∀ balance < 4, ∀ amount < 4, ∀ cap < 4, balance ≤ cap → refund balance amount cap ≤ cap := by
  decide

end RefundBoxed
