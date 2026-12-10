<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 41-04-st · model answer

`exact h` closes `triple n = 6`: it compares up to default transparency and may open the ordinary `triple`. `rw [h]` fails on `tripleR n = 6`: `rw` looks for `n + n + n` in the goal as written, and `@[reducible]` does not change that. `simp only [h]` closes `tripleR n = 6`, because `simp` unfolds reducible definitions before it matches, but fails on `triple n = 6` (no progress), because `triple` is ordinary. `decide` fails on `tripleI 2 = 6`: it evaluates by unfolding, and it may not open an irreducible definition, so reduction gets stuck. After `unfold tripleI` the goal is `n + n + n = 6`, which is `h`, so `exact h` finishes. Every answer is about permission to unfold, not about whether the sides are equal.
