---
id: 08-mx
tier: mixed
minutes: 12
lesson: 08-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Pick the tool

Three facts about natural numbers and the function `double` from this chapter. Each one needs a
different amount of work. Before you write a line, decide for each statement which of these it
needs: a case split on `n` with no hypothesis about a smaller number, an induction with one, or
neither. Write your choice down; then prove it.

1. `zero_or_succ`: every natural number is zero or one more than some number. `∃` is read "there
   exists" (typed `\exists`), and `∨` is read "or".
2. `double_ne_one`: `double n` is never 1. `≠` is read "is not equal to" (typed `\ne`).
3. `le_double`: `n` is at most `double n`. `≤` is read "at most" (typed `\le`).

Each proof body is one GAP. The statements and `double` are locked.

Repo path: `chapters/08-induction/exercises/mx-pick-the-tool/PickTheTool.lean`

Done when: `./prove check 08-mx` prints "goal met: pass".
