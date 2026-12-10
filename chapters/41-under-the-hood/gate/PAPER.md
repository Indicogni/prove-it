<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 41 paper item: addition of classes is well defined

This part is graded by you, against "41-gate paper rubric" in
`chapters/41-under-the-hood/HINTS.md`. Write it after the file passes. Write your answers in your
own `NOTES.md` (`./prove notes 41`) or on paper, then open the rubric. Write in sentences, as you
would explain the construction to a teammate who has not seen Lean.

Write `(a, b) ~ (c, d)` for "the pairs stand for the same integer", in the form your `IntRel` uses.

## 1. The proof

Prove in prose, without Lean: if `(a, b) ~ (a', b')` and `(c, d) ~ (c', d')`, then
`(a + c, b + d) ~ (a' + c', b' + d')`.

Start from what each hypothesis says as an equation between natural numbers, say which equation
you must reach, and get there by adding the two equations you have. Name every law of arithmetic
you use (commutativity, associativity, cancellation, or none of these).

Then say, in two or three sentences, why this theorem is exactly what `Quotient.lift₂` asks for
before it will define `add` on classes, and what would go wrong if it were false: which class
would `add` return when two members of the same classes gave sums in different classes?

## 2. Why not subtraction

`Nat` subtraction stops at 0: `2 - 5` is 0. Consider the relation "`a - b = c - d`, computed in
`Nat`". In three or four sentences:

- Is it reflexive, symmetric and transitive? (It is an equality of two numbers.)
- Which classes does it give? Name two integers the pairs `(0, 1)` and `(0, 2)` should stand for,
  and say what the relation does with them.
- Which locked theorem of this gate refutes it, and which theorem about `add` would also fail?

## 3. Choice-free, two ways

Every proof of this gate had to stay within `propext` and `Quot.sound`. Name two ways a teammate
might define a function out of `MyInt`, such as "the integer's sign" or `neg`, and say for each
whether it needs `Classical.choice` (lesson 41-03):

- one that picks an arbitrary member of the class and works with it;
- one that sends each pair to a canonical form first, such as `(a − b, b − a)` computed with
  `Nat`'s own subtraction, the pair with a 0 on one side, and goes through `Quotient.lift`.

Say in one sentence what makes the difference.
