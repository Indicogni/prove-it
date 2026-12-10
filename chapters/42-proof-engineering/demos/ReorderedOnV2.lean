-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReorderedOnV2
Lesson 42-04, Stretch: version 2 of a quota library replaces two lemmas and keeps the old names as
deprecated aliases. A teammate's client proofs, written against version 1 with the old names, run
here against version 2. What does each warning say, besides the new name?
-/
namespace ReorderedOnV2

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

/--
warning: `ReorderedOnV2.Quota.remaining_charge` has been deprecated: Use `ReorderedOnV2.Quota.remaining_after` instead

Note: The updated constant has a different type:
  ∀ (q : Quota) (n : Nat), (charge n q).remaining = q.remaining - n
instead of
  ∀ (n : Nat) (q : Quota), (charge n q).remaining = q.remaining - n
-/
#guard_msgs in
/-- The teammate's first client fact, proof unchanged from version 1. -/
theorem fits_v1 (q : Quota) (a : Nat) (h : a ≤ q.remaining) :
    (q.charge a).remaining + a = q.remaining := by
  have h1 := remaining_charge a q
  omega

/--
warning: `ReorderedOnV2.Quota.within_charge` has been deprecated: Use `ReorderedOnV2.Quota.charge_within` instead

Note: The updated constant has a different type:
  ∀ {q : Quota} {n : Nat}, q.used + n ≤ q.limit → (charge n q).Within
instead of
  ∀ (n : Nat) (q : Quota), q.used + n ≤ q.limit → (charge n q).Within
-/
#guard_msgs in
/-- The teammate's second client fact, proof unchanged from version 1. -/
theorem stays_within_v1 (q : Quota) (a : Nat) (h : q.used + a ≤ q.limit) :
    (q.charge a).Within := by
  exact within_charge a q h

end Quota

end ReorderedOnV2
