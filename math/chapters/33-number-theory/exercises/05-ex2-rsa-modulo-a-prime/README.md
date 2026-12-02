---
id: 33-05-ex2
tier: core
minutes: 9
lesson: 33-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# RSA modulo a prime

Prove that RSA decryption undoes encryption modulo one prime `p`. The file states two theorems, both locked. The first is Fermat's exponent, the worked theorem of lesson 33-05, supplied with its proof: `m ^ (k * (p - 1) + 1) = m` for every `m` in `ZMod p`, `0` included. The second is the claim, and its proof is yours:

```lean
theorem rsa_mod_prime {p : ℕ} [Fact (Nat.Prime p)] (e d : ℕ) (hed : p - 1 ∣ e * d - 1)
    (hpos : 0 < e * d) (m : ZMod p) : (m ^ e) ^ d = m := by
```

It says: if `p - 1` divides `e * d - 1`, so that `e * d` is one more than a multiple of `p - 1`, then encrypting with `e` and decrypting with `d` gives every `m` in `ZMod p` back. This is how RSA keys are usually described: `e * d` leaves remainder 1 on division by `p - 1`. `hpos` is there because subtraction on ℕ stops at 0: if `e * d` were 0, then `e * d - 1` would be 0, and every number divides 0.

Fermat's exponent wants its exponent written as `k * (p - 1) + 1`. The hypothesis does not have that shape, so the work is to produce it.

1. `rsa_mod_prime` (GAP `g1`): `hed` is a divisibility, so it is an `∃` (lesson 33-01). Take it apart with `obtain` into a witness `k` and its equation. Read the equation Lean gives you: which side is `p - 1` on?
2. State the equation Fermat's exponent needs with `have`: `e * d = k * (p - 1) + 1`. It follows from the step 1 equation and `hpos` by arithmetic on ℕ, which is `omega`'s territory. Before you call `omega`, compare the two products: `omega` reads a product of two variables as one unknown number, and `demos/ToyKeyCards.lean` shows what it reports when the two sides write the same product in two orders. The same file has the card for `Nat.mul_comm`, which turns one order into the other.
3. The goal is a power of a power. Turn it into one power `m ^ (e * d)`; lesson 33-05 shows the cards for the two ways to split a power of a product. Rewrite the exponent with your equation from step 2. What is left is Fermat's exponent, applied to `m` and `k`.

In this chapter the checker does not yet accept `^` in lines you type; the statement already contains every power you need, and none of the three steps has to write one. The `helpers` region is there for lemmas of your own, if you want any.

The last theorem in the file applies yours to the toy key modulo 59 (`e = 5`, `d = 5893`), with an instance saying 59 is prime. It shows that the hypotheses can hold, and it passes once your proof does.

The file is `math/chapters/33-number-theory/exercises/05-ex2-rsa-modulo-a-prime/RsaModPrime.lean`.

Done when: `./prove check 33-05-ex2` prints "goal met: pass".
