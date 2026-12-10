-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PinTheSimp
Warm-up for lesson 42-01. A copy of version 1 of the quota library, then two client theorems whose
proofs must not depend on which lemmas the library tags `@[simp]`. It says nothing about time
windows, refunds or concurrent clients.
-/
namespace PinTheSimp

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

/-- The quota has not been overdrawn. -/
def Within (q : Quota) : Prop := q.used ≤ q.limit

/-- What `remaining` means. -/
theorem remaining_eq (q : Quota) : q.remaining = q.limit - q.used := rfl

/-- A charge adds to what is used. -/
@[simp] theorem used_charge (n : Nat) (q : Quota) : (q.charge n).used = q.used + n := rfl

/-- A charge leaves the limit alone. -/
@[simp] theorem limit_charge (n : Nat) (q : Quota) : (q.charge n).limit = q.limit := rfl

/-- Two charges are one charge of the sum. -/
@[simp] theorem charge_charge (a b : Nat) (q : Quota) :
    (q.charge a).charge b = q.charge (a + b) := by
  simp only [charge, Nat.add_assoc]

/-- What a charge does to what remains. -/
@[simp] theorem remaining_charge (n : Nat) (q : Quota) :
    (q.charge n).remaining = q.remaining - n := by
  simp only [remaining, charge]
  omega

/-- After a reset, the whole limit remains. -/
@[simp] theorem remaining_reset (q : Quota) : q.reset.remaining = q.limit := by
  simp only [remaining, reset]
  omega

/-- Three charges take at most their sum off what remains. -/
theorem three_charges_bound (q : Quota) (a b c : Nat) :
    q.remaining ≤ (((q.charge a).charge b).charge c).remaining + a + b + c := by
  -- >>> GAP g1 (warm-up): a proof that names every lemma it rewrites with.
  simp only [charge_charge, remaining_charge]
  omega
  -- <<< GAP g1

/-- A charge right after a reset leaves the limit minus the charge. -/
theorem reset_then_charge (q : Quota) (n : Nat) :
    (q.reset.charge n).remaining = q.limit - n := by
  -- >>> GAP g2 (warm-up): a proof that names every lemma it rewrites with.
  simp only [remaining_charge, remaining_reset]
  -- <<< GAP g2

end Quota

end PinTheSimp
