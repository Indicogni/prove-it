---
id: 42-02-ex2m
tier: core
minutes: 8
lesson: 42-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A sealed triangle

The course library `TriSealed` defines the triangular numbers, `tri n = 0 + 1 + ⋯ + n`, seals the definition with `@[irreducible]`, and exports one fact: Gauss's formula doubled, `two_mul_tri n : 2 * tri n = n * (n + 1)`. It has no lemma for `tri 0` or for `tri (n + 1)`. Your file starts with `import TriSealed`, and the grader runs it against two versions of that library that compute `tri` in different ways. Both export the same `two_mul_tri`.

1. In the `helpers` region, state and prove `tri_zero` (the value of `tri 0`) and `tri_succ` (`tri (n + 1)` in terms of `tri n`), from `two_mul_tri` alone.
2. Prove the three locked client facts: the seventh triangular number, two steps up the triangle, and two consecutive triangular numbers that make a square. The two-step fact must use your `tri_succ`.
3. A proof that passes against one version and fails against the other depends on how `tri` is computed. Go through the formula instead.

`omega` reads a product of two variables, such as `n * n`, as one unknown number; multiply products out with `simp only [Nat.mul_add, Nat.add_mul, Nat.mul_one, Nat.one_mul] at …` first. The file is `chapters/42-proof-engineering/exercises/02-ex2m-a-sealed-triangle/SealedTriangle.lean`. A code variant of the same skill is `42-02-ex2`; do either.

**Working without the Infoview.** Your editor cannot load the library: it exists only in the grader's workspace, so the Infoview shows no goals here. Read the library's statements in this README. Put `trace_state` on its own line in a proof and run the check: it prints the goal at that line as an "information" message. Read Lean's message before the line that names a version: a mistake such as a typo fails against every version, and the check still names the first. The grader prints only the failing version's messages, never a passing version's warnings.

Done when: `./prove check 42-02-ex2m` prints "goal met: pass".
