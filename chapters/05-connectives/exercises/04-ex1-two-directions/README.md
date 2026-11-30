---
id: 05-04-ex1
tier: warm-up
minutes: 5
lesson: 05-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two directions

An equivalence `p ↔ q` holds two implications. This warm-up has two small theorems to finish, and one worked proof between them.

1. `iff_of_both` builds `p ↔ q` from its two directions. `constructor` and the `case mpr` line are written for you. Finish the `case mp` block: read its goal in the Infoview, then close it with one of the hypotheses.
2. Read the worked `of_iff_left`: it takes the direction `h.mp` out of `h : p ↔ q` and gives it `hp`. Then finish `of_iff_right`, the same shape in the other direction: from `hq : q`, get `p`. One line is enough.

File: `chapters/05-connectives/exercises/04-ex1-two-directions/IffBasics.lean`. Edit only the GAP regions.

Done when: `./prove check 05-04-ex1` prints "goal met: pass".
