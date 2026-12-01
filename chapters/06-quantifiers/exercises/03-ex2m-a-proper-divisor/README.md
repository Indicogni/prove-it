---
id: 06-03-ex2m
tier: core
minutes: 8
lesson: 06-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A proper divisor

A number with a divisor other than 1 and itself is not prime. The file supplies the course definition: `IsPrime n` says that `n` is at least 2 and that every divisor of `n` is 1 or `n`. The hypothesis `h` is a box: some `d` divides `n`, `d ≠ 1` and `d ≠ n` (`≠` is read "is not equal to", typed `\ne`).

1. `intro hp` and `obtain ⟨_, hdiv⟩ := hp` are supplied. The goal in the GAP is `False`, and `hdiv : ∀ m, m ∣ n → m = 1 ∨ m = n` speaks about every divisor of `n`.
2. Open `h`. Its pattern needs a name for the witness and one for each of the three facts about it.
3. Use `hdiv` at the divisor the box gave you. The result is an "or": split it, and close each case with the fact it clashes with (lesson 05-03).

`decide` does not help here: it computes with the goal alone, and in the GAP the goal is `False`. The witness at the end checks the theorem at 9, with the divisor 3.

The file is `chapters/06-quantifiers/exercises/03-ex2m-a-proper-divisor/ProperDivisor.lean`. A code variant of the same skill is `06-03-ex2`; do either.

Done when: `./prove check 06-03-ex2m` prints "goal met: pass".
