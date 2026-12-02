<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 32-04-st · Model answer

`contrapose! h` (anchor `w1`) was a fine move: it turned the statement into "if `x < y`, some positive `ε` has `x + ε < y`", which is true. The step that made the goal unprovable is `use y - x` (anchor `w2`): the second part of the new goal is `x + (y - x) < y`, which says `y < y` and is false for every `x` and `y`. The witness touches `y` exactly, and the inequality is strict, so it needs room. Any `ε` strictly between `0` and `y - x` works; `(y - x) / 2` is the usual pick, and `linarith` proves both facts from `h : x < y`. `use` is a CHOICE: it commits to the witness and cannot undo it.
