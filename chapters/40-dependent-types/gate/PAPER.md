<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 40 paper item: folding keeps the value

This part is graded by you, against "40-gate paper rubric" in
`chapters/40-dependent-types/HINTS.md`. Write it after the file passes. Write your answers in your
own `NOTES.md` (`./prove notes 40`) or on paper, then open the rubric. Write in sentences, as you
would explain the folder to a teammate who has not seen Lean.

Two words. An *evaluator* computes the value of an expression; *constant folding* replaces a part
whose value is already known, such as `2 + 3`, by that value before evaluation. If you prefer
algebra: the terms are built freely in two kinds of value, numbers and flags, `eval` interprets
them in `Nat` and `Bool`, and `fold` sends each term to a term of the same kind.

## 1. The proof, by structural induction

Prove in prose, without Lean, that for every term `e` of either type, the value of `fold e` is the
value of `e`. Use structural induction on `e`: one case per constructor, and in each case with
smaller terms say which induction hypotheses you have and what they say.

Write the `add a b` case in full. It has two situations: both `fold a` and `fold b` are literals,
and at least one of them is not. For each, write the value of `fold (add a b)` from the definition
of `fold`, then turn it into the value of `add a b`, naming each induction hypothesis where you
use it. Say why the second situation needs no further case split, although `fold a` could be any
of three constructors.

For `le`, `ite`, `lit` and `bool`, one or two sentences each are enough.

## 2. What the index did for you

Your `eval` returns `t.denote`: a `Nat` for one type of term and a `Bool` for the other. In two or
three sentences, say which cases a `match` on a `Term Ty.num` lists, and why the others are
missing (lesson 40-02). Then say what an evaluator for terms without a type index would have to
return for `add (lit 1) (bool true)`, and what that would cost every theorem about it.

## 3. What the statements leave open

`KeepsValue` and `TwiceIsOnce` both hold for the folder that changes nothing. Name one property of
a useful constant folder that neither states, and say which hidden check of this gate covers it
(or that none does).
