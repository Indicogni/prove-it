-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.FieldTheory.Finite.Basic
import Mathlib.Tactic.NormNum.Prime
/-!
# FermatFor509
Warm-up for lesson 33-05. A worked proof for the prime `59` is supplied as a model: put an instance
saying `59` is prime into the context, then apply the library's Fermat lemma. Adapt it to the other
prime of the toy key, `509`, in both of the library's forms. The last theorem applies yours at `2`.
-/
namespace FermatFor509

/-- A model to adapt: Fermat's little theorem for the prime `59`. -/
theorem pow_58_eq_one (a : ZMod 59) (ha : a ≠ 0) : a ^ 58 = 1 := by
  have : Fact (Nat.Prime 59) := ⟨by norm_num⟩
  exact ZMod.pow_card_sub_one_eq_one ha

/-- Fermat's little theorem for the prime `509`: every nonzero `a` has `a ^ 508 = 1`. -/
theorem pow_508_eq_one (a : ZMod 509) (ha : a ≠ 0) : a ^ 508 = 1 := by
  -- >>> GAP g1 (warm-up): adapt the model to the prime 509.
  have : Fact (Nat.Prime 509) := ⟨by norm_num⟩
  exact ZMod.pow_card_sub_one_eq_one ha
  -- <<< GAP g1

/-- The library's other form, for `509`: every `x`, `0` included, is its own 509th power. -/
theorem pow_509_eq_self (x : ZMod 509) : x ^ 509 = x := by
  -- >>> GAP g2 (warm-up): the same instance, then the library's second form of Fermat.
  have : Fact (Nat.Prime 509) := ⟨by norm_num⟩
  exact ZMod.pow_card x
  -- <<< GAP g2

/-- `pow_508_eq_one` applied at `2`, which is not `0` in `ZMod 509`. -/
theorem pow_508_eq_one_witness : (2 : ZMod 509) ^ 508 = 1 :=
  pow_508_eq_one 2 (by decide)

end FermatFor509
