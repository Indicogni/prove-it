---
id: 32-01-ex2
tier: core
minutes: 8
lesson: 32-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Odd numbers two ways

Lesson 32-01 proved that the even numbers by remainder, `{n : ℕ | n % 2 = 0}`, and the even numbers by `Even`, `{n | Even n}`, are one set. Do the same for the odd numbers, then prove an inclusion between an even set and an odd one. Both proofs are blank.

1. `odds_two_ways` (GAP `g1`): `{n : ℕ | n % 2 = 1} = {n | Odd n}`. `Odd n` means that `n = 2 * k + 1` for some `k`. Mathlib's `Nat.odd_iff` links it to remainders; lesson 32-01 shows its `#check` card, from `demos/OddAndIff.lean`.
2. `evens_shift` (GAP `g2`): `{n : ℕ | Even n} ⊆ {n | Odd (n + 1)}`. If `n = r + r`, then `n + 1` is odd. Find the `k` with `n + 1 = 2 * k + 1`.

You may state helper lemmas in the `helpers` region. `aesop`, `exact?`, `apply?`, `hint`, `decide`, `trivial` (which falls back on `decide`), `simp` and `simp_all` are turned off here: they would find the proof without the reading of membership this lesson teaches. `simp only [...]` with the lemmas you name is allowed.

The file is `math/chapters/32-sets-and-functions/exercises/01-ex2-odd-numbers-two-ways/OddTwoWays.lean`.

Done when: `./prove check 32-01-ex2` prints "goal met: pass".
