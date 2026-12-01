<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-02-st · model answer

`omega` lists three atoms, and `c := ↑(sumList (doubleAll (x :: rest)))` is the left side of the goal. The hypothesis `ih` is about `sumList (doubleAll rest)`, which appears nowhere in the goal, so nothing links `c` to what `ih` says, and `c` smaller than twice `b` looks possible. The definitions are closed: `rw [doubleAll]` must come first, so that `doubleAll rest` appears, then two `rw [sumList]` steps and `rw [ih]`. After that the goal is linear in `x` and `sumList rest`, and `omega` closes it.
