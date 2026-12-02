<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 35 twin paper item: a function with a limit at infinity is eventually bounded

This part is graded by you, against "35-gate-twin paper rubric" in
`math/chapters/35-limits/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric.

## 1. The proof in prose

The claim: let `f` be a function from the reals to the reals that converges to `A` at infinity,
in the sense of the twin's requirement. Then there are numbers `M` and `K` such that
`|f x| ≤ K` for every `x ≥ M`.

Write the proof in four to six sentences, for a reader who knows what a limit at infinity is on
paper and nothing about Lean. Your proof must:

- say which tolerance you ask the definition for, and what it gives you back;
- name `K` as a formula in `A`;
- write the chain of inequalities from `|f x - A| ≤ 1` to `|f x| ≤ K`, and name the fact about
  absolute values that the chain uses.

## 2. Where the product law uses it

The product law's proof writes `f x * g x - A * B` as `f x * (g x - B) + B * (f x - A)`. In two
or three sentences: which of the two pieces needs the bound from question 1, and why would a bound
on `|g x - B|` alone not make that piece small?

## 3. Why "eventually" and not "everywhere"

The claim bounds `f` only from `M` on. Give a function that converges to 0 at infinity and is not
bounded on the whole real line, and say why the claim is still true for it.

## 4. The sequence version

In one or two sentences: lesson 35-03 proves that a convergent sequence is bounded at every
index, not only from some index on. What does a sequence have that a function on the reals does
not, which lets the proof bound the terms before the threshold?
