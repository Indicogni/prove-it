-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WhereDidItGoWrong
Read-the-state item for lesson 42-01. Version 2 of the quota library, in which `charge_charge` is
now called `charge_add`, and the teammate's client claim of `demos/RepeatHidesRename.lean`. Here you
prove the claim with a proof that names what it uses. It says nothing about a version 3.
-/
namespace WhereDidItGoWrong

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

/-- Three charges take their sum off what remains. -/
theorem three_charges_remaining (q : Quota) (a b c : Nat) :
    remaining (charge c (charge b (charge a q))) = remaining q - (a + b + c) := by
  -- >>> GAP g1 (read-state): a proof in which every step either does its work or fails on its line.
  rw [charge_add, charge_add, remaining_charge]
  omega
  -- <<< GAP g1

end WhereDidItGoWrong
