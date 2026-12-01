---
id: 08-02-ex3
tier: stretch
minutes: 12
lesson: 08-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The odd numbers add up to a square

This item is off the clock. `1 + 3 = 4`, `1 + 3 + 5 = 9`, `1 + 3 + 5 + 7 = 16`: the first `n` odd numbers seem to add up to `n * n`. Prove it for every `n`, in GAP `g1` of `sumOdd_formula`.

It goes by induction on `n`, like the proof of `sumTo_formula` in the lesson's fold "The opening claim, closed". In the step, open the definition once with `rw`, so that the goal mentions what the hypothesis `ih` mentions, and use `ih`. Then the step multiplies an expression that contains `k` by itself, and `omega` treats such a product as an unknown number (lesson 08-02, commit b). The rewriting facts of the lesson multiply it out; their cards are in `chapters/08-induction/demos/ChapterCards.lean`:

- `Nat.mul_add`: `n * (m + k) = n * m + n * k`
- `Nat.add_mul`: `(n + m) * k = n * k + m * k`

Rewrite until the only product left is one that appears on both sides, then `omega` finishes. Before each `omega`, predict which atoms it will see.

The file is `chapters/08-induction/exercises/02-ex3-odd-squares/OddSquares.lean`. Edit only the GAP region.

Done when: `./prove check 08-02-ex3` prints "goal met: pass".
