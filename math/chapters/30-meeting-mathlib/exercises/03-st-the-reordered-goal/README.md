---
id: 30-03-st
tier: read-state
minutes: 6
lesson: 30-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The reordered goal

A teammate needed the reordered inequality, `a * b * 2 ≤ a ^ 2 + b ^ 2`. `exact?` failed on it. They had read that naming the arguments of `mul_comm` picks the product it rewrites, so they wrote `rw [mul_comm a b]`, ran `exact?` again, and it failed again. They now think Mathlib cannot handle the product in any order but its own. Their attempt is `math/chapters/30-meeting-mathlib/demos/SwapNamed.lean`: the failed search, and their proof stopped after the rewrite, with the anchor `n1` on the rewrite line. Read the goal it left:

```sh
./prove goals math/chapters/30-meeting-mathlib/demos/SwapNamed.lean
```

Or open the file in the editor and put the cursor at the end of the `rw` line of `swapped_by_name`.

1. In `ANSWERS.toml`, next to this README, answer the three questions: the goal after `rw [mul_comm a b]` (copy the inequality without the turnstile `⊢`), what that rewrite changed (one letter), and why the search failed after it (one letter).
2. In `ReorderedGoal.lean`, prove `two_mul_swapped`. Its statement is the goal the teammate's rewrite left. Plan the rewrites on paper, as in lesson 30-03: which product does each one change? Then apply `two_mul_le_add_sq`. `rw` is required, and the search tactics are refused in the check. A rewrite argument may name plain variables, as `mul_comm b a` does; the checker does not accept `^` in a term you write inside a proof yet, so an argument such as `a ^ 2` is refused: write `_` in its place, or leave the arguments out.

Files: `math/chapters/30-meeting-mathlib/exercises/03-st-the-reordered-goal/ReorderedGoal.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 30-03-st` prints "goal met: pass".
