-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DividesDef
Core (math) for lesson 12-04. You define "`a` divides `b`" from scratch, without Lean's `∣`, and
prove the locked theorems about your definition. Each theorem tests it on numbers whose answer you
already know: it must hold where `a` divides `b` and fail where it does not, for single numbers and
for whole families. The file says nothing about divisibility on `Int`.
-/
namespace DividesDef

-- >>> GAP s1 (core): a divides b, written without the symbol ∣.
def Divides (a b : Nat) : Prop :=
  ∃ k, b = a * k
-- <<< GAP s1

-- >>> GAP g1 (core): 3 divides 12.
theorem holds_ref : Divides 3 12 := by
  unfold Divides
  exists 4
-- <<< GAP g1

-- >>> GAP g2 (core): 3 does not divide 7.
theorem kills_m1 : ¬ Divides 3 7 := by
  unfold Divides
  intro h
  obtain ⟨k, hk⟩ := h
  omega
-- <<< GAP g2

-- >>> GAP g3 (core): 12 does not divide 3; the order of the arguments matters.
theorem kills_reversed : ¬ Divides 12 3 := by
  unfold Divides
  intro h
  obtain ⟨k, hk⟩ := h
  omega
-- <<< GAP g3

-- >>> GAP g4 (core): every number divides 0.
theorem holds_zero (a : Nat) : Divides a 0 := by
  unfold Divides
  exists 0
-- <<< GAP g4

-- >>> GAP g5 (core): 0 does not divide 5.
theorem kills_zero_five : ¬ Divides 0 5 := by
  unfold Divides
  intro h
  obtain ⟨k, hk⟩ := h
  omega
-- <<< GAP g5

-- >>> GAP g6 (core): a divides every multiple a * k.
theorem holds_family (a k : Nat) : Divides a (a * k) := by
  unfold Divides
  exists k
-- <<< GAP g6

-- >>> GAP g7 (core): 2 divides no odd number.
theorem kills_family (n : Nat) : ¬ Divides 2 (2 * n + 1) := by
  unfold Divides
  intro h
  obtain ⟨k, hk⟩ := h
  omega
-- <<< GAP g7

end DividesDef
