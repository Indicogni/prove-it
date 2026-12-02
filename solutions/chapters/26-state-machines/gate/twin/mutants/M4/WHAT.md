<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Leaves the `lose` case of `ringInv_step` as `sorry`: losing a token only lowers the count, so there is nothing to check.

Fails: "the proof still contains `sorry`" in `ringInv_step`, and in `mutual_exclusion`, which uses it. A case you are sure of is still a case to prove.

lesson: 26-03
