---
id: 33-05-ex3
tier: stretch
minutes: 15
lesson: 33-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The toy key works

Lesson 33-05 tested the toy key on 2000 messages. Prove it for every natural number. The file states two theorems, both locked. The first is RSA modulo a prime, with its exponent condition written as an equation, `e * d = k * (p - 1) + 1`; it is supplied as a statement for you to prove once and use twice. The second is the claim:

```lean
theorem toy_rsa_correct (m : ℕ) : (m ^ 5) ^ 5893 ≡ m [MOD 30031] := by
```

`a ≡ b [MOD n]` is read "`a` is congruent to `b` modulo `n`", and typed `\equiv`. It means the two numbers leave the same remainder on division by `n`, as its definition shows (`demos/ToyKeyCards.lean`):

```lean
/--
info: def Nat.ModEq : ℕ → ℕ → ℕ → Prop :=
fun n a b => a % n = b % n
-/
#guard_msgs in
#print Nat.ModEq
```

So the statement says that decrypting the encryption of `m` gives back `m`, up to multiples of 30031. Two more cards from the same file. The first joins two clocks: when `m` and `n` share no factor, agreeing modulo `m` and modulo `n` is the same as agreeing modulo `m * n` (the uniqueness half of the Chinese remainder theorem). The second moves a congruence into `ZMod c`: equal casts are congruent numbers.

```lean
/--
info: Nat.modEq_and_modEq_iff_modEq_mul {a b m n : ℕ} (hmn : m.Coprime n) : a ≡ b [MOD m] ∧ a ≡ b [MOD n] ↔ a ≡ b [MOD m * n]
-/
#guard_msgs in
#check Nat.modEq_and_modEq_iff_modEq_mul
```

```lean
/-- info: ZMod.natCast_eq_natCast_iff (a b c : ℕ) : ↑a = ↑b ↔ a ≡ b [MOD c] -/
#guard_msgs in
#check ZMod.natCast_eq_natCast_iff
```

1. `rsa_mod_prime` (GAP `g1`): the last step of your Core, then the lesson's Fermat's exponent proved in place. Turn the power of a power into one power, rewrite with `hed`, then split on `m = 0` as `examples/FermatExponent.lean` does.
2. `toy_rsa_correct` (GAP `g2`): 30031 is 59 times 509, two primes with no common factor. `Nat.modEq_and_modEq_iff_modEq_mul` turns one congruence modulo `59 * 509` into two, one modulo each prime. Split the goal that way.
3. Modulo 59, move the statement into `ZMod 59` with `ZMod.natCast_eq_natCast_iff`, read right to left, and let `push_cast` move the cast inside the powers.
4. Then it is `rsa_mod_prime` with `k = 508`: supply the instance for 59 as the warm-up did, and give `5 * 5893 = 508 * (59 - 1) + 1` (proved by `norm_num`) for `hed`. Modulo 509, the same with `k = 58`.

In this chapter the checker does not yet accept `^` in lines you type; the statements already contain every power you need. Any helper about powers has to write `^` in its statement and is refused for now, so prove Fermat's exponent in place, inside `rsa_mod_prime`. The `helpers` region is there for other lemmas of your own, if you want any. The theorem after `rsa_mod_prime` is supplied: it applies it to the toy key modulo 59, to show that its hypotheses can hold.

The statement says nothing about how hard the key is to break: lesson 33-05's `:::not-proved` block lists what it leaves out.

The file is `math/chapters/33-number-theory/exercises/05-ex3-the-toy-key-works/ToyKeyCorrect.lean`.

Done when: `./prove check 33-05-ex3` prints "goal met: pass".
