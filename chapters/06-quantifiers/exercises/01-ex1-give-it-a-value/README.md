---
id: 06-01-ex1
tier: warm-up
minutes: 5
lesson: 06-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Give it a value

`P` and `Q` stand for any two properties of natural numbers, and `h : ∀ n, P n → Q n` says: every number that has `P` has `Q`. A proof of a `∀` is a function, so you use it by giving it a number.

1. Read the worked proof `use_at_two`. It gives `h` the number 2, then hands the result the proof `h2 : P 2`.
2. Fill GAP g1 in `use_at_three`: the same move at 3.
3. Fill GAP g2 in `any_value`: the goal is a `∀`. Name an arbitrary number and its hypothesis, then close the goal.

`use_at_two` and `use_at_three` each have a witness at the end of the file: the theorem applied to a concrete property, which `./prove check` proves once your proofs are done.

Repo path: `chapters/06-quantifiers/exercises/01-ex1-give-it-a-value/ForallBasics.lean`

Done when: `./prove check 06-01-ex1` prints "goal met: pass".
