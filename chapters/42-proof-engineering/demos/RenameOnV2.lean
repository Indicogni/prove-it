-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RenameOnV2
Lesson 42-04: a teammate's client file, written against version 1 of the quota library, run
against version 2. Version 2 renamed `charge_charge` to `charge_add` and `remaining_le` to
`remaining_le_limit`, and kept both old names as deprecated aliases. Does the client still build,
and what does each warning ask for?
-/
namespace RenameOnV2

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

/-! The teammate's client file starts here; it was written against version 1. -/

/--
warning: `RenameOnV2.Quota.charge_charge` has been deprecated: Use `RenameOnV2.Quota.charge_add` instead

Hint: Replace the deprecated name:
  c̵h̵a̵r̵g̵e̵_̵c̵h̵a̵r̵g̵e̵c̲h̲a̲r̲g̲e̲_̲a̲d̲d̲
-/
#guard_msgs in
/-- After a reset, two charges leave the limit minus their sum. -/
theorem remaining_reset_charges (q : Quota) (a b : Nat) :
    ((q.reset.charge a).charge b).remaining = q.limit - (a + b) := by
  rw [charge_charge] -- @at r1
  rw [remaining_charge, remaining_reset] -- @at r2

/--
warning: `RenameOnV2.Quota.remaining_le` has been deprecated: Use `RenameOnV2.Quota.remaining_le_limit` instead

Hint: Replace the deprecated name:
  remaining_le_̲l̲i̲m̲i̲t̲
-/
#guard_msgs in
/-- What remains is at most the limit plus any amount. -/
theorem remaining_le_add (q : Quota) (n : Nat) : q.remaining ≤ q.limit + n := by
  have h := remaining_le q -- @at r3
  omega -- @at r4

end Quota

end RenameOnV2
