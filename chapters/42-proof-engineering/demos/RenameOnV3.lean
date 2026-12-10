-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RenameOnV3
Lesson 42-04: the same teammate's client file as `RenameOnV2.lean`, unchanged, run against
version 3 of the quota library. Version 3 deleted the two deprecated aliases that version 2 kept.
Where does Lean stop, and what does it say?
-/
namespace RenameOnV3

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit. Truncated subtraction: 0 once `used` passes `limit`. -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- Start a new period: nothing used, same limit. -/
def reset (q : Quota) : Quota := ⟨0, q.limit⟩

/-- Two charges are one charge of the sum. Called `charge_charge` in version 1. -/
@[simp] theorem charge_add (a b : Nat) (q : Quota) :
    (q.charge a).charge b = q.charge (a + b) := by
  simp only [charge, Nat.add_assoc]

/-- What a charge does to what remains. -/
@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    (q.charge n).remaining = q.remaining - n := by
  simp only [remaining, charge]
  omega

/-- After a reset, the whole limit remains. -/
@[simp] theorem remaining_reset (q : Quota) : q.reset.remaining = q.limit := by
  simp only [remaining, reset]
  omega

/-- What remains is at most the limit. Called `remaining_le` in version 1. -/
theorem remaining_le_limit (q : Quota) : q.remaining ≤ q.limit := by
  simp only [remaining]
  omega

/-! The teammate's client file starts here; it was written against version 1. -/

/-- After a reset, two charges leave the limit minus their sum. -/
theorem remaining_reset_charges (q : Quota) (a b : Nat) :
    ((q.reset.charge a).charge b).remaining = q.limit - (a + b) := by
  rw [charge_charge] -- @at m1
  rw [remaining_charge, remaining_reset] -- @at m2

/-- What remains is at most the limit plus any amount. -/
theorem remaining_le_add (q : Quota) (n : Nat) : q.remaining ≤ q.limit + n := by
  have h := remaining_le q -- @at m3
  omega -- @at m4

end Quota

end RenameOnV3
