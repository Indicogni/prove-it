<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-06-ex1 · model answer

Each statement is about one literal array, so Lean can compute both sides, and `rfl` (or `decide`) closes it. Index 5 of a three-element array is out of range, so `?` gives `none`; index 1 is in range, so `!` gives the element itself, `20`, with no `some` around it. `push` adds one element at the end: the size goes from three to four, and `toList` lists the elements in order with the new one last. These are facts about four arrays, checked one by one; they say nothing about an array the program reads at run time, which is why the program's own code uses `?` or a proof when an index might be out of range.
