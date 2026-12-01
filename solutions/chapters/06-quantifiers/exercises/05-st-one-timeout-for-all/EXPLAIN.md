<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 06-05-st · Model answer

In `ConstantTimeout` the proof dies at `exists 300` (anchor `s2`): after it the goal is `r ≤ 300` for an arbitrary `r`, and `r = 301` makes that false, so no later tactic can close it. The step chose a witness before using the one name that mattered: `r` already existed when `t` was chosen, and the statement `∀ r, ∃ t, …` allows `t` to depend on it, but `300` ignores it. Any constant fails for the same reason, because costs have no upper bound. The fix writes the witness in terms of `r`: for the stricter requirement, `t = r + 50`, and `Nat.le_refl (r + 50)` proves `r + 50 ≤ r + 50`.
