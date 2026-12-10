-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpQuestion
Lesson 42-01: ask `simp?` what the hook's `simp` did against version 1 of the quota library, then
write that list down. Does the pinned proof pass against both versions?
-/
namespace SimpQuestion

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

-- Version 1 of the library.
namespace V1

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

@[simp] theorem charge_charge (a b : Nat) (q : Quota) :
    charge b (charge a q) = charge (a + b) q := by
  simp only [charge, Nat.add_assoc]

@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    remaining (charge n q) = remaining q - n := by
  simp only [remaining, charge]
  omega

end V1

-- Version 2: `remaining_charge` is no longer tagged `@[simp]`.
namespace V2

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

@[simp] theorem charge_charge (a b : Nat) (q : Quota) :
    charge b (charge a q) = charge (a + b) q := by
  simp only [charge, Nat.add_assoc]

theorem remaining_charge (n : Nat) (q : Quota) :
    remaining (charge n q) = remaining q - n := by
  simp only [remaining, charge]
  omega

end V2

/--
info: Try this:
  [apply] simp only [charge_charge, remaining_charge]
-/
#guard_msgs in
open V1 in
example (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp?
  omega

-- The same question against version 2: `remaining_charge` is not in the simp set.
/--
info: Try this:
  [apply] simp only [charge_charge]
-/
#guard_msgs in
open V2 in
example (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp?
  rw [remaining_charge]
  omega

open V1 in
/-- The pinned proof against version 1. -/
theorem two_charges_bound_v1 (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp only [charge_charge, remaining_charge]
  omega

open V2 in
/-- The same pinned proof against version 2. -/
theorem two_charges_bound_v2 (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp only [charge_charge, remaining_charge]
  omega

end SimpQuestion
