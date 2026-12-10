-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BrittleOnV2
Lesson 42-01's error: the hook's client proof, run against version 2 of the quota library, where
`remaining_charge` is no longer tagged `@[simp]`. Lean underlines one line. Is that line the one
to change?
-/
namespace BrittleOnV2

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

@[simp] theorem charge_charge (a b : Nat) (q : Quota) :
    charge b (charge a q) = charge (a + b) q := by
  simp only [charge, Nat.add_assoc]

/-- In version 2 this lemma is no longer tagged `@[simp]`. -/
theorem remaining_charge (n : Nat) (q : Quota) :
    remaining (charge n q) = remaining q - n := by
  simp only [remaining, charge]
  omega

/-- Two charges take at most `a + b` units off what remains. -/
theorem two_charges_bound (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp -- @at b1
  omega -- @at b2

end BrittleOnV2
