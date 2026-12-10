-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ThreeChargesOnV1
Lesson 42-01, read-the-state item: a teammate's client proof against version 1 of a quota
library. Step through it and note what each line leaves. Then run the same proof against version 2,
in `demos/RepeatHidesRename.lean`.
-/
namespace ThreeChargesOnV1

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- Two charges are one charge of the sum (version 1's name). -/
theorem charge_charge (a b : Nat) (q : Quota) : charge b (charge a q) = charge (a + b) q := by
  simp only [charge, Nat.add_assoc]

/-- What a charge does to what remains. -/
theorem remaining_charge (n : Nat) (q : Quota) : remaining (charge n q) = remaining q - n := by
  simp only [remaining, charge]
  omega

/-- The teammate's client claim: three charges take their sum off what remains. -/
theorem three_charges_remaining (q : Quota) (a b c : Nat) :
    remaining (charge c (charge b (charge a q))) = remaining q - (a + b + c) := by
  repeat rw [charge_charge] -- @at t1
  rw [remaining_charge] -- @at t2
  omega -- @at t3

end ThreeChargesOnV1
