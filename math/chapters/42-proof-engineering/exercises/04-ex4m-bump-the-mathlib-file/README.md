---
id: 42-04-ex4m
tier: stretch
minutes: 15
lesson: 42-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Bump the Mathlib file

A small course library, `TriSumLib`, builds triangular numbers on top of Mathlib's finite sums: `∑ i ∈ range (n + 1), i` is read "the sum of i, for i in the range below n + 1", that is `0 + 1 + ⋯ + n` (lesson 34-02 on the math path; `range m` is the finite set of the numbers below `m`). Your teammate's file proved two facts against version 1. Since then, version 2 renamed `tri_eq_sum` to `tri_eq_sum_range` and kept a deprecated alias, and version 3 deleted it. Both versions keep `tri_add_one` and `two_mul_tri : 2 * tri n = n * (n + 1)`.

1. `two_mul_sum_range`: rewrite the sum as a triangular number, right to left with the renamed lemma (`rw [← …]`), then use Gauss's formula.
2. `not_sum_le_two_mul`: the teammate's version began with `push_neg`, which the pinned Mathlib deprecates (lesson 42-04 shows its warning) and the grader refuses. Prove the negation directly: assume the bound for every `n` (`intro h`), specialize it at a number where it fails, turn the sum there into a triangular number, and let `decide` show the contradiction.
3. Use only names both versions have, and leave no deprecation warning in your file.

This is an optional math-lens extra, off the clock; the chapter's Stretch is the core item `42-04-ex3`, which `./prove check` grades on every path. The file is `math/chapters/42-proof-engineering/exercises/04-ex4m-bump-the-mathlib-file/BumpTheMathlibFile.lean`, in the math package: run `cd math && lake exe cache get` once first if you have not (lesson 30-01 on the math paths; on a software path you need this setup before anything else here).

Your editor can load the file once the Mathlib setup is done, because it sits in the math package, but it cannot load `TriSumLib`, which exists only in the grader's workspace: read the grader's output instead.

Done when: `./prove check 42-04-ex4m` prints "goal met: pass".
