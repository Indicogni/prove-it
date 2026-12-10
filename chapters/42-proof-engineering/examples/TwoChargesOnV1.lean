-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TwoChargesOnV1
Lesson 42-01: the hook's client proof against version 1 of the quota library, where
`remaining_charge` is still tagged `@[simp]`. Compare the goal after `simp` here with the goal
after the same line in `demos/BrittleOnV2.lean`.
-/
namespace TwoChargesOnV1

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

/-- In version 1 this lemma is tagged `@[simp]`. -/
@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    remaining (charge n q) = remaining q - n := by
  simp only [remaining, charge]
  omega

/-- Two charges take at most `a + b` units off what remains. -/
theorem two_charges_bound (q : Quota) (a b : Nat) :
    remaining q ≤ remaining (charge b (charge a q)) + a + b := by
  simp -- @at a1
  omega -- @at a2

end TwoChargesOnV1
