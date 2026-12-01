<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-03-st · Model answer

After `unfold averageOf` the goal is `5 ≤ [].sum / [].length`. The sum and the length of the empty list are both 0, so the right side is `0 / 0`, the junk value 0, and `5 ≤ 0` is false: no proof can close the goal. The hypothesis `h` says that every member of the empty list is at least 5; the empty list has no members, so `h` holds vacuously and cannot be false (12-02). The claim therefore fails at exactly this input, with a true premise and a junk conclusion. The guard `xs ≠ []` removes the one input where an average has no paper meaning, and with it the claim says what the teammate meant.
