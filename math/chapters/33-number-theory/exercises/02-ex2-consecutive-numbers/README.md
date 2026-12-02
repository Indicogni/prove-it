---
id: 33-02-ex2
tier: core
minutes: 8
lesson: 33-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Consecutive numbers

Prove that two numbers next to each other share no factor above 1: for every `n`, `Nat.gcd n (n + 1) = 1`. On paper: a number that divides both `n` and `n + 1` divides their difference, which is 1, and the only natural number that divides 1 is 1 itself.

1. `gcd_succ_eq_one` (GAP `g1`): the statement is locked and the proof is blank. Name the gcd first, with `set`, so that every later line is short.
2. Record what the gcd divides: two facts, one for `n` and one for `n + 1`. Lesson 33-02 shows the two library names that give them.
3. Turn "divides `n` and divides `n + 1`" into "divides 1", then "divides 1" into "equals 1". Lesson 33-02 shows the two library facts for these steps, `Nat.dvd_add_right` and `Nat.dvd_one`. Both are `↔` statements: `.mp` uses one from left to right.

You may state helper lemmas in the `helpers` region. `simp`, `simp_all`, `norm_num`, `aesop` and `hint` are turned off: each closes this goal from Mathlib's lemma set without the argument. Use `exact?` to find a name, then paste the line it suggests; a final file may not contain `exact?` or `apply?`. A shorter proof through a library fact the search suggests is a fine answer, if you can say what that fact states. The statement has no hypotheses, so there is nothing to witness.

The file is `math/chapters/33-number-theory/exercises/02-ex2-consecutive-numbers/ConsecutiveCoprime.lean`.

Done when: `./prove check 33-02-ex2` prints "goal met: pass".
