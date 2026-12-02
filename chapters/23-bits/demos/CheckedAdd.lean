-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CheckedAdd
Lesson 23-04, code lens: the other common repair. Rust's `checked_add` returns `None` when the sum
would wrap; here `checkedAdd` does the same, with `Option`. A wrapped sum is smaller than the
first operand, so the code can detect the wrap after it happened. Is the check built on it the
same as the specification about numbers? Same route as `safeCanAfford_iff`: split, move
every word fact to `Nat`, finish with `omega`.
-/
namespace CheckedAdd

/-- The sum of two words, or `none` when the true sum does not fit in 64 bits. -/
def checkedAdd (a b : UInt64) : Option UInt64 :=
  if a + b < a then none else some (a + b)

/-- The payments check with a checked sum: a sum that would wrap is a refusal. -/
def checkedCanAfford (bal cost fee : UInt64) : Bool :=
  match checkedAdd cost fee with
  | none => false
  | some total => total ≤ bal

theorem checkedCanAfford_iff (bal cost fee : UInt64) :
    checkedCanAfford bal cost fee = true ↔ cost.toNat + fee.toNat ≤ bal.toNat := by
  unfold checkedCanAfford checkedAdd
  have hc := UInt64.toNat_lt cost
  have hf := UInt64.toNat_lt fee
  have hb := UInt64.toNat_lt bal
  by_cases h : cost.toNat + fee.toNat < 2 ^ 64
  · have hsum : (cost + fee).toNat = cost.toNat + fee.toNat := by
      rw [UInt64.toNat_add]
      omega
    have hnot : ¬(cost + fee < cost) := by
      rw [UInt64.lt_iff_toNat_lt]
      omega
    simp only [hnot, ite_false, decide_eq_true_eq, UInt64.le_iff_toNat_le, hsum]
  · have hsum : (cost + fee).toNat = cost.toNat + fee.toNat - 2 ^ 64 := by
      rw [UInt64.toNat_add]
      omega
    have hwrap : cost + fee < cost := by
      rw [UInt64.lt_iff_toNat_lt]
      omega
    simp only [hwrap, ite_true, Bool.false_eq_true, false_iff]
    omega

/-- The repair of the lesson: compare the price with the balance, then the fee with what is left. -/
def safeCanAfford (bal cost fee : UInt64) : Bool := cost ≤ bal && fee ≤ bal - cost

theorem safeCanAfford_iff (bal cost fee : UInt64) :
    safeCanAfford bal cost fee = true ↔ cost.toNat + fee.toNat ≤ bal.toNat := by
  unfold safeCanAfford
  grind

/-- Both repairs give the same answer on every input: each one means the same fact about numbers. -/
theorem checkedCanAfford_eq_safe (bal cost fee : UInt64) :
    checkedCanAfford bal cost fee = safeCanAfford bal cost fee := by
  rw [Bool.eq_iff_iff, checkedCanAfford_iff, safeCanAfford_iff]

/-- info: 'CheckedAdd.checkedCanAfford_eq_safe' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms checkedCanAfford_eq_safe

end CheckedAdd
