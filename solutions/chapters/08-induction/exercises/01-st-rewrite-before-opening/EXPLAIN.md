<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-01-st · Model answer

The teammate's `rw [ih]` failed because `rw` rewrites only a term that is written in the goal, and the goal said `seats (k + 1)`, not `seats k`, the left side of `ih`. `seats k` is hidden inside the definition: the line of `seats` for `n + 1` says that `seats (k + 1)` is `seats k + 4`, and nothing shows that until the definition is opened. The working step opens it with `rw [seats]`, then `rw [ih]` finds `seats k` and replaces it by `4 * k + 2`, and `omega` finishes `4 * k + 2 + 4 = 4 * (k + 1) + 2`. The refusal said nothing about the claim; it said the hypothesis did not fit the goal yet. The theorem is about `seats` on `Nat` and nothing else.
