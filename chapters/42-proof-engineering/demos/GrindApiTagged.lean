-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# GrindApiTagged
Lesson 42-02: the library of `GrindApi`, now with a characterizing lemma for each operation, each
tagged `@[grind =]`. Does the client's one-word proof go through now?
-/
namespace GrindApiTagged

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

namespace Quota

/-- Units left before the limit (0 once the limit is passed). Sealed: clients use `remaining_eq`. -/
@[irreducible] def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- What `remaining` means. -/
@[grind =] theorem remaining_eq (q : Quota) : q.remaining = q.limit - q.used := by
  unfold remaining
  rfl

/-- A charge adds to what is used. -/
@[grind =] theorem used_charge (n : Nat) (q : Quota) : (q.charge n).used = q.used + n := rfl

/-- A charge leaves the limit alone. -/
@[grind =] theorem limit_charge (n : Nat) (q : Quota) : (q.charge n).limit = q.limit := rfl

/-- A client fact: a charge never increases what remains. -/
theorem charge_remaining_le (q : Quota) (n : Nat) : (q.charge n).remaining ≤ q.remaining := by
  grind

-- Which axioms do the three tagged lemmas use, and which does the `grind` proof use?
/-- info: 'GrindApiTagged.Quota.remaining_eq' does not depend on any axioms -/
#guard_msgs in
#print axioms remaining_eq

/-- info: 'GrindApiTagged.Quota.used_charge' does not depend on any axioms -/
#guard_msgs in
#print axioms used_charge

/-- info: 'GrindApiTagged.Quota.limit_charge' does not depend on any axioms -/
#guard_msgs in
#print axioms limit_charge

end Quota

end GrindApiTagged
