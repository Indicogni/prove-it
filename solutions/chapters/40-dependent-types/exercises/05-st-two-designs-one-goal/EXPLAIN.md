<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 40-05-st · Model answer

In the vector design `cases xs` left one goal, `cons`: an empty vector has length 0, which is never `n + 1`, so Lean did not produce that case, and the tail it took out has the shorter type `Vec α n`. `rfl` closes the goal, because both sides compute to the first value. In the list design `cases xs` left two goals, `nil` first and then `cons`. In the `nil` goal the hypothesis has become `[] ≠ []`, which contradicts `rfl`, so `exact absurd rfl h` closes it; the `cons` goal closes by `rfl`. The type `Vec α (n + 1)` did the work that the hypothesis `h` and the default `d` do in the list design. Neither proof says anything about when the readings arrive.
