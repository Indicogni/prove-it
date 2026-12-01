<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 07 twin paper item: counting a list twice, one reason per line

This part is graded by you, against "07-gate-twin paper rubric" in
`chapters/07-equality/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric.

## 1. The calculation

Rule B2 of the twin, `length_twice`, says that for all lists `xs` and `ys` of numbers, the join
`xs ++ ys ++ xs` has length `2 * xs.length + ys.length`. Write `|xs|` for the length of `xs`.
Prove it on paper:

> |xs ++ ys ++ xs| = 2 · |xs| + |ys|

Write it as a chain of equations, one equation per line, each line starting with `=`, and after
each line its reason in brackets: the law in words (for example "the length of a join is the sum
of the lengths"), the library equation it corresponds to (for example `List.length_append`), and
which join or which sum it applies to. No line may use two laws at once, and the last lines are
plain arithmetic: name each law of addition you use.

## 2. Which join comes first

`xs ++ ys ++ xs` has no brackets on the page. In one or two sentences, say how Lean groups it, and
which join a first `rw [List.length_append]` therefore rewrites (lesson 07-02, "Which match").

## 3. Where `omega` stops

`omega` alone gives up on `length_comm`, `(xs ++ ys).length = (ys ++ xs).length`, but closes it
after both lengths are spread out. In two or three sentences, say what `omega` treats as one
unknown number before the rewrites and after them, and why that decides whether it can prove the
goal (lesson 07-05).
