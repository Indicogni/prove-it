-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotaLib (version 3 for 42-04-ex3)
Version 3 deletes the two deprecated aliases that version 2 kept: `remaining_charge` and
`within_charge` are gone. Only `remaining_after` and `charge_within` remain.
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

/-- The quota has not been overdrawn. -/
def Within (q : Quota) : Prop := q.used ≤ q.limit

/-- What `remaining` means. -/
theorem remaining_eq (q : Quota) : q.remaining = q.limit - q.used := rfl

/-- What a charge does to what remains: the quota first, then the amount. -/
theorem remaining_after (q : Quota) (n : Nat) : (q.charge n).remaining = q.remaining - n := by
  simp only [remaining, charge]
  omega

/-- A charge that fits under the limit keeps the quota within it. -/
theorem charge_within {q : Quota} {n : Nat} (h : q.used + n ≤ q.limit) : (q.charge n).Within := h

end Quota

end QuotaLib
