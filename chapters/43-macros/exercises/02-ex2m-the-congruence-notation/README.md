---
id: 43-02-ex2m
tier: core
minutes: 8
lesson: 43-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The congruence notation

`ModEq n a b` says that `a` and `b` leave the same remainder when divided by `n`. Give it the notation mathematicians write, then prove two facts about it.

1. In the command gap `s1`, declare the notation `a ≡ b [MOD n]` for `ModEq n a b` (`≡` is read "is congruent to" and typed `\==`). The course's hidden checks play the colleagues who will write with it, as a paper does. A sum or product inside a side belongs to that side: one check is `add_multiple (a n : Nat) : a + n ≡ a [MOD n]`, a congruence of `a + n` and `a`. Two congruences can be joined by `∧`, and a whole congruence can stand under `¬`. Choose the level that reads every such line as intended, using the table of {{lesson 43-02}}, and justify it in EXPLAIN IT. Do not make it `local`: the hidden checks come after your namespace ends.
2. In the proof gaps `g1` and `g2`, prove `mod_add_self` (adding the modulus leaves the remainder unchanged) and `mod_mul_self` (a multiple of the modulus leaves remainder 0). The locked statements write `ModEq` by name, and the statement lock compares them, outside your file, with the course's text; your notation is for the statements other people write. Here the modulus `n` is a variable, and `omega` reads `%` only by a numeral, so after unfolding `ModEq` it cannot finish. The library's facts about `%`, such as `Nat.add_mod_right` (`(x + z) % z = x % z`), are in the default `simp` set.
3. Before you check, predict what the grader says if you declare the notation at level `max`. Then try it.

Your declaration runs while Lean reads the file, during your check too.

The file is `chapters/43-macros/exercises/02-ex2m-the-congruence-notation/CongruenceNotation.lean`. A code variant of the same skill is `43-02-ex2`; do either.

Done when: `./prove check 43-02-ex2m` prints "goal met: pass".
