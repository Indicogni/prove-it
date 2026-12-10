-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotaSealed (version 2)
The course library for 42-02-ex2, version 2. The body of `remaining` changed: it now tests for an
overdrawn quota and returns 0 itself, instead of leaning on truncated subtraction. The sealed
interface is the same as in version 1: `remaining_eq`, `used_charge` and `limit_charge` keep their
statements.
-/
namespace QuotaSealed

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit (0 once the limit is passed). Sealed: clients use `remaining_eq`. -/
@[irreducible] def remaining (q : Quota) : Nat :=
  if q.used ≤ q.limit then q.limit - q.used else 0

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- What `remaining` means: the limit minus what is used, truncated at 0. -/
theorem remaining_eq (q : Quota) : q.remaining = q.limit - q.used := by
  unfold remaining
  split
  · rfl
  · omega

/-- A charge adds to what is used. -/
@[simp] theorem used_charge (n : Nat) (q : Quota) : (q.charge n).used = q.used + n := rfl

/-- A charge leaves the limit alone. -/
@[simp] theorem limit_charge (n : Nat) (q : Quota) : (q.charge n).limit = q.limit := rfl

end Quota

end QuotaSealed
