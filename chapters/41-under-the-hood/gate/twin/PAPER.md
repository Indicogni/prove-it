<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 41 twin paper item: addition of durations is well defined

This part is graded by you, against "41-gate-twin paper rubric" in
`chapters/41-under-the-hood/HINTS.md`. Write it after the file passes. Write your answers in your
own `NOTES.md` (`./prove notes 41`) or on paper, then open the rubric. Write in sentences, as you
would explain the construction to a teammate who has not seen Lean.

Write `(h, m) ~ (h', m')` for "the pairs stand for the same duration", in the form your `DurRel`
uses.

## 1. The proof

Prove in prose, without Lean: if `(h₁, m₁) ~ (h₁', m₁')` and `(h₂, m₂) ~ (h₂', m₂')`, then
`(h₁ + h₂, m₁ + m₂) ~ (h₁' + h₂', m₁' + m₂')`.

Start from what each hypothesis says as an equation between natural numbers, say which equation
you must reach, and get there from the two you have. Name every law of arithmetic you use
(distributivity of `60 ·` over `+`, commutativity, associativity).

Then say, in two or three sentences, why `total` needs its own obligation before `Quotient.lift`
will define it, and why that obligation is shorter than the one for `add`.

## 2. Why not the minute hand

Consider the relation "the minutes agree modulo 60", the number the minute hand shows. In three or
four sentences:

- Is it reflexive, symmetric and transitive?
- Which pairs does it put in the class of `(0, 0)`? Name two durations it confuses.
- Which locked theorem of the twin refutes it, and which definition could you no longer write?

## 3. Choice-free, two ways

Every proof of the twin had to stay within `propext` and `Quot.sound`. Name two ways to define a
function out of `Duration`, such as `total` or "the minutes past the hour", and say for each
whether it needs `Classical.choice` (lesson 41-03):

- one that picks an arbitrary member of the class and works with it;
- one that sends each pair to a canonical form first, such as the pair whose minutes are below 60,
  and goes through `Quotient.lift`.

Say in one sentence what makes the difference.
