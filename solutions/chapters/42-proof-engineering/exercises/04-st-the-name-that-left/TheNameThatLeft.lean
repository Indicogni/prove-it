-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TheNameThatLeft
Read-the-state item for lesson 42-04. A copy of version 3 of the quota library, which deleted the
deprecated aliases `charge_charge` and `remaining_le`, and the teammate's client claim of
`demos/RenameOnV3.lean`. Here you prove the claim against version 3. It says nothing about a
version 4.
-/
namespace TheNameThatLeft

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

/-- After a reset, two charges leave the limit minus their sum. -/
theorem remaining_reset_charges (q : Quota) (a b : Nat) :
    ((q.reset.charge a).charge b).remaining = q.limit - (a + b) := by
  -- >>> GAP g1 (read-state): the teammate's proof, with the name version 2's warning asks for.
  rw [charge_add]
  rw [remaining_charge, remaining_reset]
  -- <<< GAP g1

end Quota

end TheNameThatLeft
