<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 32 paper item: Cantor's diagonal, with Boolean tests

This part is graded by you, against "32-gate paper rubric" in
`math/chapters/32-sets-and-functions/HINTS.md`. Write your answers in your own `NOTES.md` or on
paper, then open the rubric.

## 1. The proof in prose

The claim: let `α` be any type, and let `f` send each `a : α` to a Boolean test `f a : α → Bool`.
Then some test is not `f a` for any `a`. This is `cantor_bool` in `SetsAndFunctions.lean`.

Write the proof in four to six sentences, for a reader who knows what a function and a Boolean
are, and nothing about Lean. Your proof must:

- say which test `f` misses, as a formula in `f`, and say in words what it does at a point `x`;
- say what happens if some `a` had `f a` equal to that test, and which single input you look at;
- end in a contradiction that a reader can check without trusting you.

## 2. Where the diagonal is

Draw, or describe in two sentences, a table with one row per `a` and one column per `x`, whose
entry in row `a` and column `x` is `f a x`. Where in that table does the test from question 1 read
its values, and why does it differ from every row?

## 3. Why no classical axiom is needed

`cantor_bool` is held to the constructive axiom list, and Mathlib's version for `Set α`
(`Function.cantor_surjective`, the chapter's hook in `demos/CantorHook.lean`) depends on no axioms
at all. In two or three sentences, say why the contradiction in question 1 needs no case split on
an arbitrary proposition. For the Boolean version, say what you split on instead; for the `Set α`
version, say why a statement of the form "`p` if and only if not `p`" is already refutable without
excluded middle.

## 4. What the theorem does not say

In one or two sentences: `cantor_bool` holds for a type `α` with one element. What does it say
there, in plain words? What does it not tell you about how many functions `α → Bool` there are
when `α` is infinite?
