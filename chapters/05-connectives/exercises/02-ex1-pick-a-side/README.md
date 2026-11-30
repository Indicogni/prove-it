---
id: 05-02-ex1
tier: warm-up
minutes: 5
lesson: 05-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pick a side

Read the worked proof `or_of_left` first: with a proof of `p` in hand, it proves `p ∨ q` by choosing the left side. Then fill the two GAPs. In `or_of_right` you hold a proof of `q`: choose the side you can prove. In `of_or_self` the hypothesis `p ∨ p` is already split for you; both cases hand you a proof of `p`, and the first case is done. Finish the second.

The file is `chapters/05-connectives/exercises/02-ex1-pick-a-side/OrBasics.lean`.

Done when: `./prove check 05-02-ex1` prints "goal met: pass".
