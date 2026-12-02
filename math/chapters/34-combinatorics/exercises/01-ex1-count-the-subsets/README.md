---
id: 34-01-ex1
tier: warm-up
minutes: 5
lesson: 34-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Count the subsets

Two size questions about finite sets of natural numbers, both with blank proofs:

- `card_subsets_range_twelve` (GAP `g1`): the number of subsets of `Finset.range 12`.
- `evens_le_range` (GAP `g2`): the size of `{0, 2, 4}` is at most the size of `Finset.range 5`, shown without counting either set.

Lesson 34-01's two worked counts, `card_subsets_range_four` and `range_three_le`, are the models.

What the checker requires: each proof names the size lemma its statement is about (`Finset.card_powerset` in the first, `Finset.card_le_card` in the second). `simp`, `simp_all`, `simpa`, `aesop`, `exact?`, `apply?` and `hint` are turned off; `simp only` stays on. `decide` on the first statement runs into Lean's default recursion limit (`demos/DecideLimits.lean` pins the message).

The file is `math/chapters/34-combinatorics/exercises/01-ex1-count-the-subsets/SubsetCounts.lean`.

Done when: `./prove check 34-01-ex1` prints "goal met: pass".
