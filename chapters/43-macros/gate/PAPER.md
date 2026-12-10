<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 43 paper item: membership, by hand

This part is graded by you, against "43-gate paper rubric" in `chapters/43-macros/HINTS.md`.
Write it after the file passes. Write your answers in your own `NOTES.md` (`./prove notes 43`) or
on paper, then open the rubric. Write in sentences, for a reader who knows integers and
inequalities but has never seen Lean.

## 1. The proof

Prove in prose: if `x` lies in the half-open range from `lo` to `hi`, and `d ≥ 0`, and
`x + d < hi`, then `x + d` lies in the same range.

Start from what "lies in the range" means, say which fact gives each of the two bounds, and say
where each hypothesis is used. Then say which hypothesis the proof could not do without, and give
numbers for `lo`, `hi`, `x` and `d` that show the conclusion fails when that hypothesis is dropped.

## 2. How the statement is read

In your notation the conclusion is written `x + d ∈ᵢ [lo, hi)`. In two sentences: how does Lean
group that text, and why does the level you gave the notation make that the grouping? Name the
other operator involved and compare the two levels.
