---
id: 43-01-ex2m
tier: core
minutes: 8
lesson: 43-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read through the notation

`ModRead.lean` defines congruence the way a number theorist uses it: `ModEq n a b` says that `a` and `b` leave the same remainder on division by `n`. A `notation` line lets you write it as on paper, `a ≡ b [MOD n]` (read "a is congruent to b modulo n"; `≡` is typed `\==`). Both are course text: read them, do not change them.

The notation is gone before any tactic runs: Lean has already put `ModEq n a b` in its place. `omega` reads arithmetic with `+`, numerals, `*` by a numeral and `%` by a numeral, but it does not look inside definitions such as `ModEq`. Both statements here fix the modulus as a numeral (7 and 5) for that reason: with a variable modulus, `omega` could not read the `%` even after unfolding. The general fact behind `add_two_mod`, for any modulus, is Mathlib's `Nat.ModEq.add_right`.

1. `seven_mul_add`: try `omega` alone first and read its message. Then prove the statement.
2. `add_two_mod`: adding 2 to both sides keeps a congruence modulo 5. The hypothesis `h` is written with the same notation as the goal.

The file also holds `add_two_mod_witness`, which applies `add_two_mod` to 17 and 2. It shows that the hypothesis of `add_two_mod` can hold; do not change it.

File: `chapters/43-macros/exercises/01-ex2m-read-through-the-notation/ModRead.lean`

Done when: `./prove check 43-01-ex2m` prints "goal met: pass".
