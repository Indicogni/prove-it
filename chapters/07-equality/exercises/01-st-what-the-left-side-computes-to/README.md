---
id: 07-01-st
tier: read-state
minutes: 6
lesson: 07-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What the left side computes to

A teammate wanted to show that the optimiser rule `e * 1 ⇒ e` is sound, on chapter 02's expression tree. They had the fact `hz : ∀ n : Nat, 0 + n = n` in hand and wrote `rfl`. Lean refused. Read their attempt, `chapters/07-equality/demos/MulOneStuck.lean`, and its error:

```sh
./prove check chapters/07-equality/demos/MulOneStuck.lean
```

1. In `ANSWERS.toml`, under `computes_to`, write what the left side `(e.mul (Expr.num 1)).eval` computes to, once nothing more computes. Work it out with the definitions: one line of `eval`, then the lines of `*` (`a * 0 = 0`, `a * (m + 1) = a * m + a`), then `+`. Write it as Lean prints it, with `e.eval` for `Expr.eval e` and a space on each side of `+`. You can test a candidate in the editor: on the goal, `change <candidate> = e.eval` is accepted when the candidate computes to the same thing as the left side. Lean also accepts the frames on the way, so pick the one where nothing more computes. Undo the line afterwards.
2. Prove `eval_mul_one_of` in the starter. `rfl` cannot do it, and the fact the proof needs is in `hz`. `exact` compares types by computation, so you need no `change` line.

Repo path: `chapters/07-equality/exercises/01-st-what-the-left-side-computes-to/`

Done when: `./prove check 07-01-st` prints "goal met: pass".
