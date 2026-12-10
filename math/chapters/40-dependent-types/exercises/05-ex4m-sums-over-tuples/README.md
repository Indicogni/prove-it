---
id: 40-05-ex4m
tier: stretch
minutes: 15
lesson: 40-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Sums over tuples

Lesson 40-05's third design keeps a tuple of `n` values as a function `Fin n → ℕ`: one value for each index below `n`. Mathlib uses this design, and its finite sums `∑ i, a i` (read "the sum of `a i` over every `i : Fin n`", typed `\sum`) come with it. This item is in the math package: run `cd math && lake exe cache get` once first if you have not (lesson 30-01).

1. Write `scaleT c a`, the tuple `a` with every coordinate multiplied by `c`, in region `s1`. Two closed evaluations pin it down (`scaleT_at`, `scaleT_at_zero`).
2. Prove `sum_scaleT`: scaling every coordinate by `c` scales the sum by `c`.
3. Prove `sum_snoc`: `Fin.snoc a x` is the tuple `a` with one more coordinate `x` at the end, a function out of `Fin (n + 1)`. Its sum is the sum of `a`, plus `x`.

Finding the Mathlib lemmas is part of the task: the grader accepts any Mathlib name here (`search = true`). Look for a lemma that splits a sum over `Fin (n + 1)` into the first `n` indices and the last one, and for what `Fin.snoc` gives at each of them. Compare with lesson 40-04: the vector design needed a cast to state that the empty batch on the right changes nothing; here no cast appears. Why not?

This is an off-the-clock Stretch on the math lens. The file is `math/chapters/40-dependent-types/exercises/05-ex4m-sums-over-tuples/TupleSums.lean`, in the math package: run `cd math && lake exe cache get` once first if you have not.

Done when: `./prove check 40-05-ex4m` prints "goal met: pass".
