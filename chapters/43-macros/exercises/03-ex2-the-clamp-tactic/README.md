---
id: 43-03-ex2
tier: core
minutes: 8
lesson: 43-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The clamp tactic

The file supplies chapter 00's `clamp` on `Int`. Write a tactic `clamp_cases` that proves facts about `clamp` in one step: bounds, equations, and facts in which `clamp` appears only in a hypothesis.

1. In the GAP `s1`, declare the tactic `clamp_cases` (category `tactic`, no arguments). It may expand to any tactics you have met, except `sorry`.
2. Prove each of `clamp_le_hi`, `lo_le_clamp` and `mem_of_clamp_eq` with the single line `clamp_cases`.
3. Run the check. The course's hidden checks use `clamp_cases` on facts about `clamp` that the file does not state, with `clamp` in the goal or in a hypothesis.

Lesson 43-03's version of the tactic proves the two bounds. Try it first on all three theorems and read the error it gives on `mem_of_clamp_eq`: it says what your tactic must also handle.

A macro you write runs while Lean reads the file, during your check too.

File: `chapters/43-macros/exercises/03-ex2-the-clamp-tactic/ClampTactic.lean`

Done when: `./prove check 43-03-ex2` prints "goal met: pass".
