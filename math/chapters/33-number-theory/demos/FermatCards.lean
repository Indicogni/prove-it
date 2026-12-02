-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# FermatCards
Fermat's little theorem in the library, its instance argument, and how to supply it. Then the
theorem's own conditions tested: a prime modulus, a composite one, and the toy key's modulus
`30031`. Which powers come back to `1`?
-/
namespace FermatCards

/--
info: ZMod.pow_card_sub_one_eq_one {p : ℕ} [Fact (Nat.Prime p)] {a : ZMod p} (ha : a ≠ 0) : a ^ (p - 1) = 1
-/
#guard_msgs in
#check ZMod.pow_card_sub_one_eq_one

/-- info: ZMod.pow_card {p : ℕ} [Fact (Nat.Prime p)] (x : ZMod p) : x ^ p = x -/
#guard_msgs in
#check ZMod.pow_card

/-- Fermat for `59`, with the instance supplied from a proof that `59` is prime. -/
theorem pow_58_eq_one (a : ZMod 59) (ha : a ≠ 0) : a ^ 58 = 1 := by
  have : Fact (Nat.Prime 59) := ⟨by norm_num⟩
  exact ZMod.pow_card_sub_one_eq_one ha

#eval (2 : ZMod 59) ^ 58 -- @at prime59

#eval (2 : ZMod 4) ^ 3 -- @at composite4

#eval (2 : ZMod 30031) ^ 30030 -- @at toyModulus

#eval (2 : ZMod 341) ^ 340 -- @at pseudo341

/-- info: Nat.Prime.dvd_mul {p m n : ℕ} (pp : Nat.Prime p) : p ∣ m * n ↔ p ∣ m ∨ p ∣ n -/
#guard_msgs in
#check Nat.Prime.dvd_mul

end FermatCards
