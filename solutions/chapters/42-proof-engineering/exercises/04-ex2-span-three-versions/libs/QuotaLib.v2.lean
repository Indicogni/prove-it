-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotaLib (version 2 for 42-04-ex2)
Version 2 renames two lemmas: `remaining_le` is now `remaining_le_limit`, and `charge_charge` is
now `charge_add`. The old names stay for one release as deprecated aliases, so clients written
against version 1 still build, with a warning that names the new lemma.
-/
namespace QuotaLib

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

/-- The quota has not been overdrawn. -/
def Within (q : Quota) : Prop := q.used ≤ q.limit

/-- What `remaining` means. -/
theorem remaining_eq (q : Quota) : q.remaining = q.limit - q.used := rfl

/-- A charge adds to what is used. -/
@[simp] theorem used_charge (n : Nat) (q : Quota) : (q.charge n).used = q.used + n := rfl

/-- A charge leaves the limit alone. -/
@[simp] theorem limit_charge (n : Nat) (q : Quota) : (q.charge n).limit = q.limit := rfl

/-- Two charges are one charge of the sum. Called `charge_charge` in version 1. -/
@[simp] theorem charge_add (a b : Nat) (q : Quota) :
    (q.charge a).charge b = q.charge (a + b) := by
  simp only [charge, Nat.add_assoc]

/-- The version 1 name, kept for one release. -/
@[deprecated charge_add (since := "2026-12-01")]
theorem charge_charge (a b : Nat) (q : Quota) :
    (q.charge a).charge b = q.charge (a + b) :=
  charge_add a b q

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

/-- The version 1 name, kept for one release. -/
@[deprecated remaining_le_limit (since := "2026-12-01")]
theorem remaining_le (q : Quota) : q.remaining ≤ q.limit :=
  remaining_le_limit q

end Quota

end QuotaLib
