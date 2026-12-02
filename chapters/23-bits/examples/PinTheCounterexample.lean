-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PinTheCounterexample
Lesson 23-02: a counterexample in the editor is a message; a counterexample as a theorem is
checked every time the file builds. The payments check from the chapter's hook approves a price
larger than the balance; the theorem below says so for one named triple, and `decide` checks it.
-/
namespace PinTheCounterexample

/-- The affordability check as shipped: the price plus the fee must not exceed the balance.
Amounts count the smallest currency unit. -/
def canAfford (bal cost fee : UInt64) : Bool := cost + fee ≤ bal

/-- Some balance, price and fee pass the check although the price alone exceeds the balance. -/
theorem canAfford_approves_overdraft :
    ∃ bal cost fee : UInt64, canAfford bal cost fee = true ∧ bal < cost :=
  ⟨100, 0xFFFF_FFFF_FFFF_FFFF, 2, by decide⟩

end PinTheCounterexample
