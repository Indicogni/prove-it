<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Closes `toList_cast` with `grind`, which puts the batch and its cast in one class of equal terms.

Fails: the tactic policy. `grind` is turned off and `toList_cast` must use `cases`: the exercise is taking an equation between two variables apart.

lesson: 40-04
