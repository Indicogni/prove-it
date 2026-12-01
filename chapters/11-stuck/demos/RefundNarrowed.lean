-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RefundNarrowed
Lesson 11-02: the refund promise checked by `decide` in a smaller box, with every input below
2, and then in the smallest box, below 1. Which box fails, and how many inputs are left to try?
-/
namespace RefundNarrowed

/-- The refund service of lesson 11-01: the wallet may never hold more than `cap` credits. -/
def refund (balance amount cap : Nat) : Nat :=
  if amount ≤ cap then balance + amount else cap

/--
error: Tactic `decide` proved that the proposition
  ∀ (balance : Nat),
    balance < 2 →
      ∀ (amount : Nat), amount < 2 → ∀ (cap : Nat), cap < 2 → balance ≤ cap → refund balance amount cap ≤ cap
is false
-/
#guard_msgs in
/-- The promise, for every input below 2. -/
theorem refund_le_cap_below_two :
    ∀ balance < 2, ∀ amount < 2, ∀ cap < 2, balance ≤ cap → refund balance amount cap ≤ cap := by
  decide

/-- The promise, for every input below 1: only balance 0, amount 0, cap 0. -/
theorem refund_le_cap_below_one :
    ∀ balance < 1, ∀ amount < 1, ∀ cap < 1, balance ≤ cap → refund balance amount cap ≤ cap := by
  decide

end RefundNarrowed
