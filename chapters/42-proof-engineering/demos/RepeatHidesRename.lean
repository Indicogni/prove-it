-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RepeatHidesRename
Lesson 42-01, read-the-state item: the teammate's proof of `examples/ThreeChargesOnV1.lean`, run
unchanged against version 2 of the library. Which line reports an error, and which line changed
what it did?
-/
namespace RepeatHidesRename

/-- A usage quota: a client may use up to `limit` units, and `used` counts what it has used. -/
structure Quota where
  used : Nat
  limit : Nat

/-- Units left before the limit (0 once the limit is passed). -/
def remaining (q : Quota) : Nat := q.limit - q.used

/-- Record `n` more units of use. -/
def charge (n : Nat) (q : Quota) : Quota := ⟨q.used + n, q.limit⟩

/-- Two charges are one charge of the sum. Version 2's release notes: renamed from `charge_charge`. -/
theorem charge_add (a b : Nat) (q : Quota) : charge b (charge a q) = charge (a + b) q := by
  simp only [charge, Nat.add_assoc]

/-- What a charge does to what remains. -/
theorem remaining_charge (n : Nat) (q : Quota) : remaining (charge n q) = remaining q - n := by
  simp only [remaining, charge]
  omega

/-- The teammate's client claim, proof unchanged. -/
theorem three_charges_remaining (q : Quota) (a b c : Nat) :
    remaining (charge c (charge b (charge a q))) = remaining q - (a + b + c) := by
  repeat rw [charge_charge] -- @at h1
  rw [remaining_charge] -- @at h2
  omega -- @at h3

end RepeatHidesRename
