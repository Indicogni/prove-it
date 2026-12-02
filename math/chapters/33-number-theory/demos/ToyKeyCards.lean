-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ToyKeyCards
The library facts behind the toy RSA key. What is a `Fact`, and what does instance search find
with one and without one? Which rewrites turn a power of a power into one power? What does
`a ≡ b [MOD n]` unfold to, and how does a statement modulo `59` and one modulo `509` become one
statement modulo `30031`? And what does Euler's theorem add?
-/
namespace ToyKeyCards

/--
info: class Fact (p : Prop) : Prop
number of parameters: 1
fields:
  Fact.out : p
constructor:
  Fact.mk {p : Prop} (out : p) : Fact p
-/
#guard_msgs in
#print Fact

/--
error: failed to synthesize
  Field (ZMod 59)

Hint: Additional diagnostic information may be available using the `set_option diagnostics true` command.
-/
#guard_msgs in
#synth Field (ZMod 59)

/-- With an instance saying `59` is prime in the context, instance search finds the field. -/
example : Field (ZMod 59) := by
  have : Fact (Nat.Prime 59) := ⟨by norm_num⟩
  exact inferInstance

-- The cards below are stated for an element `m` of `ZMod p` and natural exponents.
variable {p : ℕ} (m : ZMod p) (n j : ℕ)

/-- info: pow_succ m n : m ^ (n + 1) = m ^ n * m -/
#guard_msgs in
#check pow_succ m n

/-- info: pow_mul m j n : m ^ (j * n) = (m ^ j) ^ n -/
#guard_msgs in
#check pow_mul m j n

/-- info: pow_mul' m j n : m ^ (j * n) = (m ^ n) ^ j -/
#guard_msgs in
#check pow_mul' m j n

/-- info: zero_pow : n ≠ 0 → 0 ^ n = 0 -/
#guard_msgs in
#check (zero_pow : n ≠ 0 → (0 : ZMod p) ^ n = 0)

/-- info: one_pow n : 1 ^ n = 1 -/
#guard_msgs in
#check (one_pow n : (1 : ZMod p) ^ n = 1)

/-- info: one_mul m : 1 * m = m -/
#guard_msgs in
#check one_mul m

/--
info: def Nat.ModEq : ℕ → ℕ → ℕ → Prop :=
fun n a b => a % n = b % n
-/
#guard_msgs in
#print Nat.ModEq

/-- info: ZMod.natCast_eq_natCast_iff (a b c : ℕ) : ↑a = ↑b ↔ a ≡ b [MOD c] -/
#guard_msgs in
#check ZMod.natCast_eq_natCast_iff

/--
info: Nat.modEq_and_modEq_iff_modEq_mul {a b m n : ℕ} (hmn : m.Coprime n) : a ≡ b [MOD m] ∧ a ≡ b [MOD n] ↔ a ≡ b [MOD m * n]
-/
#guard_msgs in
#check Nat.modEq_and_modEq_iff_modEq_mul

/-- The two primes of the toy modulus share no factor. -/
example : Nat.Coprime 59 509 := by norm_num

#eval Nat.gcd 59 509 -- @at gcdPrimes

/-- info: ZMod.pow_totient {n : ℕ} (x : (ZMod n)ˣ) : x ^ n.totient = 1 -/
#guard_msgs in
#check ZMod.pow_totient

#eval Nat.totient 30031 -- @at totient

/-- info: Nat.mul_comm (n m : ℕ) : n * m = m * n -/
#guard_msgs in
#check Nat.mul_comm

-- `omega` reads a product of two variables as one unknown number. Are `k * (p - 1)` and
-- `(p - 1) * k` the same unknown to it?
/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  b ≥ 0
  a ≥ 1
  a - b ≤ 0
where
 a := ↑e * ↑d
 b := ↑k * ↑(p - 1)
-/
#guard_msgs in
example (e d p k : ℕ) (hk : e * d - 1 = (p - 1) * k) (hpos : 0 < e * d) :
    e * d = k * (p - 1) + 1 := by
  omega

end ToyKeyCards
