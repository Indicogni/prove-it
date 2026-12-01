<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-02-st · Model answer

The goal is `refund = 0` until `exfalso` (anchor `s2`), which replaces it with `False`. `exfalso` is a CHOICE: if the hypotheses could all hold, it would leave a goal nothing can prove. Here it is harmless, because `hSmall` and `hReview` (with `hBig`, derived from `hReview`) already contradict each other, so `False` is provable. The linter names `hRefund`, the only hypothesis about the refund: the proof never needed it, and that is the clue that the conclusion came from the clash and not from the refund rule. `small_review_clash` states the clash with only the two hypotheses that cause it.
