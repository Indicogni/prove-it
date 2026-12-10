-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# QuotaLib (version 2 for 42-04-ex3)
Version 2 replaces two lemmas and keeps the old names as deprecated aliases. The replacements are
not drop-ins: `remaining_after` takes the quota first and the amount second, the reverse of
`remaining_charge`, and `charge_within` takes the quota and the amount as implicit arguments,
where `within_charge` took them explicitly. Each alias is marked `+typeChanged`, so the warning at
every use prints the new type next to the old one.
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

/-- The version 1 lemma, kept for one release. -/
@[deprecated remaining_after +typeChanged (since := "2026-12-01")]
theorem remaining_charge (n : Nat) (q : Quota) : (q.charge n).remaining = q.remaining - n :=
  remaining_after q n

/-- A charge that fits under the limit keeps the quota within it. -/
theorem charge_within {q : Quota} {n : Nat} (h : q.used + n ≤ q.limit) : (q.charge n).Within := h

/-- The version 1 lemma, kept for one release. -/
@[deprecated charge_within +typeChanged (since := "2026-12-01")]
theorem within_charge (n : Nat) (q : Quota) (h : q.used + n ≤ q.limit) : (q.charge n).Within :=
  charge_within h

end Quota

end QuotaLib
