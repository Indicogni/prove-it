<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 45-01-st model answer

After `simp only [total]` the cons case reads `x ≤ y + total ys`: the definition of `total` has been unfolded once, so the induction hypothesis about `total ys` now fits. `grind` alone, with no induction, assigned `x := 1` and `total xs := 0`; those values satisfy every linear fact it held, but no board containing a score of 1 has total 0, because every score is at most the total. `total_pos_of_mem` states that consequence and follows from `le_total` and `omega`. Its witness, the board `[1]`, shows the two hypotheses can hold together.
