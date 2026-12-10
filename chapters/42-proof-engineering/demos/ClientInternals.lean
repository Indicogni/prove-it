-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClientInternals
Lesson 42-03, read-the-state item: a teammate's client proof, written against version 1 of the
quota library `QuotaKit`, copied here as one ordinary file. The library's README lists its API:
`Quota`, `remaining`, `charge`, `remaining_eq`, `used_charge`, `limit_charge`, `remaining_charge`.
Step through the proof and watch which names the goal mentions after each line.
-/
namespace ClientInternals

/-- Internal, not part of the API: the units between `used` and `limit`. -/
def gapOf (used limit : Nat) : Nat := limit - used

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit; 0 once `used` passes `limit`. -/
def remaining (q : Quota) : Nat := gapOf q.used q.limit

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- What `remaining` means. -/
theorem remaining_eq (q : Quota) : q.remaining = q.limit - q.used := rfl

/-- A charge adds to what is used. -/
@[simp] theorem used_charge (n : Nat) (q : Quota) : (q.charge n).used = q.used + n := rfl

/-- A charge leaves the limit alone. -/
@[simp] theorem limit_charge (n : Nat) (q : Quota) : (q.charge n).limit = q.limit := rfl

/-- What a charge does to what remains. -/
@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    (q.charge n).remaining = q.remaining - n := by
  simp only [remaining, charge, gapOf]
  omega

end Quota

/-- A client fact proved through the API alone: what remains is at most the limit. -/
theorem remaining_le_limit (q : Quota) : q.remaining ≤ q.limit := by
  rw [Quota.remaining_eq]
  omega

/-- The teammate's client theorem: charging everything that remains leaves nothing. -/
theorem charge_exhausts (q : Quota) : (q.charge q.remaining).remaining = 0 := by
  unfold Quota.remaining -- @at c1
  unfold gapOf -- @at c2
  simp only [Quota.used_charge, Quota.limit_charge] -- @at c3
  omega -- @at c4

end ClientInternals
