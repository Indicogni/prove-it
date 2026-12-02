<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 35 paper item: a positive limit keeps the terms positive

This part is graded by you, against "35-gate paper rubric" in
`math/chapters/35-limits/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric.

## 1. The proof in prose

The claim: let `a` be a sequence of real numbers that converges to `L`, in the sense of the gate's
requirement, and suppose `L > 0`. Then from some index on, every term is greater than `L/2`.

Write the proof in four to six sentences, for a reader who knows what a limit is on paper and
nothing about Lean. Your proof must:

- say which tolerance you ask the definition for, and why that tolerance is allowed;
- say what the definition gives you back, and from which index on it holds;
- write the chain of inequalities that takes a term from "within the tolerance of `L`" to "greater
  than `L/2`", one step per line, and name the fact each step uses.

## 2. Why the tolerance must be positive

The definition only answers for positive tolerances. In two sentences: what goes wrong in your
proof if `L` were 0 or negative, and which step of question 1 used `L > 0`?

## 3. "At most" and "less than"

The requirement says "at most that tolerance". Suppose you asked for the tolerance `L/2`: the
definition then gives `|a n - L| ≤ L/2`. In two or three sentences: what does that give for `a n`,
and is it enough for the strict `a n > L/2`? Which tolerance fixes it, and would `L/2` have been
enough if the definition said "less than"?

## 4. What the claim does not say

In one or two sentences: the claim says nothing about the terms before the index it finds. Give a
sequence that converges to 1 and has a negative term, and say from which index on your proof
guarantees its terms are above 1/2.
