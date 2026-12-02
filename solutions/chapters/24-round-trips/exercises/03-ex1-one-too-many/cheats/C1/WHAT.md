<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Closes every case in one line with `simp_all [takeExact]`, which feeds the induction hypothesis its own side condition without the step being written out.

Refused by the item's `tactics_deny` (review round 1): choosing the induction, and applying `ih` at the tail with the length fact it needs, is the skill.

lesson: 24-03
