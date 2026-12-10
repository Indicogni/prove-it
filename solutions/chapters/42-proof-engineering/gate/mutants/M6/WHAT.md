<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Updates `covered_apply` to version 2: four bullets, one per move, in the order `Move` lists them.

Fails: against version 3, which adds `sell` after `ship`: the four bullets close four cases and `case sell` is left unsolved. A proof by `cases m <;> …` does not count the cases.

lesson: 42-01
