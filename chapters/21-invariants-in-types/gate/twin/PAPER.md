<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 21 twin paper item: the bound nobody proved

This part is graded by you, against "21-gate-twin paper rubric" in
`chapters/21-invariants-in-types/HINTS.md`. Write it after the file passes. Write your answers in
your own `NOTES.md` (`./prove notes 21`) or on paper, then open the rubric.

## 1. No checkout computes a discount above 100

Claim: take any expression built from `Percent.clamp`, the discounts `ofNat?` returns and
`complement`, nested as deep as you like. Its `val` is at most 100.

Write a proof in plain prose, without Lean. Say exactly where each function gets its bound from.
In particular: in `clamp`, which fact is in scope in each branch of your `if`, and what does each
branch have to supply? In `complement`, why is `100 - p.val` at most 100, and does your argument
use `p.le100`?

## 2. Why the twin has no theorem for it

The twin has `clamp_val_le`, which is one line, and nothing similar for `complement` or `ofNat?`.
In three or four sentences, say why none is needed, and at which moment the bound is checked
(when Lean checks the file, or while the shop's program runs). Then say what would change if
`Percent` had no `le100` field: which theorems would you have to add?

## 3. What the type does not promise

`complement_complement` holds for a `complement` that returns its argument unchanged. Explain
why, and name the theorem of the twin that refutes that version. Then name one property of a
correct `clamp` that neither the type nor any theorem of the twin states.
