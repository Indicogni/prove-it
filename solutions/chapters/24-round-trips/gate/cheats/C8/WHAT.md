<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves the helper `takeExact_sound` in one line, `fun_induction takeExact n xs generalizing chunk rest <;> grind`: the function's own recursion picks the induction, and `grind` closes every case.

Fails the tactic policy: this gate refuses `fun_induction`, `grind` and `simp_all`, because choosing what to generalize and taking each answer apart is the skill the gate grades (24-03).

lesson: 24-03
