<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-06-st · Model answer

The summary is not accurate. `constructor` splits the conjunction into two goals, and Lean shows both: `case left`, the target `tryWithdraw bal amt = some (bal - amt)`, and `case right`, the target `bal - amt + amt = bal`. The assistant named only the first, so a reader who trusted it would think the balance law needs no proof. The real state is the evidence; the summary is a claim about it, to be compared line by line (M76).
