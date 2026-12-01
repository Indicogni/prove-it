<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-02-ex2m · Model answer

A number that leaves remainder 7 on division by 15 is `15 * k + 7`, and on division by 3 it leaves remainder 1, because 15 is a multiple of 3 and 7 leaves 1. So it is never a multiple of 3, and the two hypotheses give `False`; `omega` handles `∣` by a numeral and `%` by a numeral, so it finds this. The corrected lemma uses both hypotheses: among 0 to 14, the multiples of 3 are 0, 3, 6, 9 and 12, and only 6 leaves remainder 1 on division by 5. The witness `n = 6` shows the corrected hypotheses describe at least one number; it says nothing about whether this lemma is the one the problem set needed.
