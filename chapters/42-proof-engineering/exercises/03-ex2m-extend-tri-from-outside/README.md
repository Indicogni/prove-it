---
id: 42-03-ex2m
tier: core
minutes: 8
lesson: 42-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Extend tri from outside

`tri n` is the `n`-th triangular number, `0 + 1 + ⋯ + n`. Your file starts with `import TriKit`, and the grader checks it against two versions of that library. Both offer the same API, and only this:

| Name | Statement |
|---|---|
| `tri : Nat → Nat` | the `n`-th triangular number |
| `tri_zero` (`@[simp]`) | `tri 0 = 0` |
| `tri_succ` (`@[simp]`) | `tri (n + 1) = tri n + (n + 1)` |

Behind the API, version 1 defines `tri` by recursion, one term per step, in an ordinary Lean file. Version 2 is a `module` file that computes `tri n` by Gauss's closed form, `n * (n + 1) / 2`, through a helper private to the module. The two versions are the same function: `n * (n + 1)` is always even, so `Nat`'s `/ 2`, which rounds down, loses nothing. A proof that uses only `tri_zero` and `tri_succ` cannot tell them apart.

1. Both theorems below follow from one law about `tri (m + n)` that the API lacks. Find it on paper first: lay the numbers `1, …, m + n` out as the numbers up to `m`, then `m + 1, …, m + n`. State the law in the `helpers` region and prove it by induction, through the API. Any name and form you choose is accepted, and so is the same argument written inside each theorem. If you did `42-01-ex2m`, you have met this law: check whether your proof there used only `tri_zero` and `tri_succ`.
2. `tri_two_mul` (GAP `g1`): `tri (2 * n) = 2 * tri n + n * n`.
3. `tri_le_tri` (GAP `g2`): if `m ≤ n`, then `tri m ≤ tri n`.

The last theorem applies `tri_le_tri` to `m = 2` and `n = 5`, which meet its hypothesis; it passes once your proof does.

Your editor cannot load `TriKit`; run `./prove check 42-03-ex2m`, which names the version that failed.

File: `chapters/42-proof-engineering/exercises/03-ex2m-extend-tri-from-outside/ExtendTri.lean`

**Working without the Infoview.** Your editor cannot load the library: it exists only in the grader's workspace, so the Infoview shows no goals here. Read the library's statements in the table above. Put `trace_state` on its own line in a proof and run the check: it prints the goal at that line as an "information" message. Read Lean's message before the line that names a version: a mistake such as a typo fails against every version, and the check still names the first. The grader prints only the failing version's messages, never a passing version's warnings.

Done when: `./prove check 42-03-ex2m` prints "goal met: pass".
