---
id: 40-02-ex2m
tier: core
minutes: 15
lesson: 40-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A divisor of every entry

A vector of `n` natural numbers, `xs : Vec Nat n`, has an entry at every slot `i : Fin n`, read with `xs.get i`, and a sum, `xs.sum`. Both are given in `DivisorEach.lean`. On paper: if d divides each of a₁, …, aₙ, then d divides a₁ + ⋯ + aₙ. Here you write the hypothesis yourself.

> `DividesEach d xs`: `d` divides the entry of `xs` at every slot.

1. Write the body of `DividesEach` in the `s1` region; its type stays as given. `∣` is read "divides" (typed `\mid`), and `∀ i : Fin n, …` is read "for every slot `i` below `n`, …".
2. Prove `dividesEach_nil` and `dividesEach_cons`. Together they say that your definition means what the sentence says: nothing to check for the empty vector, and for one entry more, the first entry and the rest. A definition that says something else (for example "`d` divides the sum") fails one of them.
3. Prove `dvd_sum`: a divisor of every entry divides the sum. {{name Nat.dvd_add}} ({{lesson 04-03}}) adds two divisibility facts.
4. Prove `parity_zero`: `parity k` is defined by matching on `k % 2`, and a number whose parity is 0 has remainder 0. This fact is where the lesson's last move, `cases h : e`, is the direct route: the check asks for `cases` in this proof (so write `cases h : e` here, not its `rcases` form) and refuses `omega` in it.

A recursive `DividesEach`, by `match` on `xs`, also works. Write the constructors in full, `Vec.nil` and `Vec.cons a ys` (a bare `nil` would name a new variable), and write `0 = 0` for "nothing to check", since `True` is not in the course's vocabulary.

The check refuses `Vec.sum` inside `DividesEach`, so the definition cannot restate the conclusion.

File: `chapters/40-dependent-types/exercises/02-ex2m-a-divisor-of-every-entry/DivisorEach.lean`

Done when: `./prove check 40-02-ex2m` prints "goal met: pass".
