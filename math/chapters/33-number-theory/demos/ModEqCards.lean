-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ModEqCards
The mathematician's "mod": `a ≡ b [MOD n]`. What does it unfold to? Which steps of algebra does it
survive? What is its version over `ℤ`, and which lemmas carry it, or a divisibility, into `ZMod n`?
-/
namespace ModEqCards

/--
info: def Nat.ModEq : ℕ → ℕ → ℕ → Prop :=
fun n a b => a % n = b % n
-/
#guard_msgs in
#print Nat.ModEq

/-- `7` and `3` leave the same remainder on division by `4`. -/
example : 7 ≡ 3 [MOD 4] := rfl

/--
info: Nat.ModEq.add {n a b c d : ℕ} (h₁ : a ≡ b [MOD n]) (h₂ : c ≡ d [MOD n]) : a + c ≡ b + d [MOD n]
-/
#guard_msgs in
#check Nat.ModEq.add

/--
info: Nat.ModEq.mul {n a b c d : ℕ} (h₁ : a ≡ b [MOD n]) (h₂ : c ≡ d [MOD n]) : a * c ≡ b * d [MOD n]
-/
#guard_msgs in
#check Nat.ModEq.mul

/-- info: Nat.ModEq.pow {n a b : ℕ} (m : ℕ) (h : a ≡ b [MOD n]) : a ^ m ≡ b ^ m [MOD n] -/
#guard_msgs in
#check Nat.ModEq.pow

/-- Ten is one more than nine, so every power of ten is congruent to a power of one. -/
theorem ten_pow_modEq (n : ℕ) : 10 ^ n ≡ 1 ^ n [MOD 9] :=
  Nat.ModEq.pow n rfl

/--
info: def Int.ModEq : ℤ → ℤ → ℤ → Prop :=
fun n a b => a % n = b % n
-/
#guard_msgs in
#print Int.ModEq

/-- Over `ℤ` the remainder of `-1` on division by `4` is `3`. -/
example : (-1 : ℤ) ≡ 3 [ZMOD 4] := rfl

/-- info: ZMod.natCast_eq_natCast_iff (a b c : ℕ) : ↑a = ↑b ↔ a ≡ b [MOD c] -/
#guard_msgs in
#check ZMod.natCast_eq_natCast_iff

/-- info: ZMod.intCast_zmod_eq_zero_iff_dvd (a : ℤ) (b : ℕ) : ↑a = 0 ↔ ↑b ∣ a -/
#guard_msgs in
#check ZMod.intCast_zmod_eq_zero_iff_dvd

end ModEqCards
