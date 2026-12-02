<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 23 paper item: three comparisons instead of one sum

This part is graded by you, against "23-gate paper rubric" in `chapters/23-bits/HINTS.md`. Write
it after the file passes. Write your answers in your own `NOTES.md` (`./prove notes 23`) or on
paper, then open the rubric.

Throughout, `a`, `f`, `r` and `b` are natural numbers: the amount, the fee, the reserve and the
balance. `−` is subtraction in `Nat`, which stops at 0 (lesson 01-02; `demos/ThreeMinusFive.lean` shows `3 - 5` in `Nat`).

## 1. The law in `Nat`

Prove, in prose:

> `a + f + r ≤ b` holds if and only if all three of `a ≤ b`, `f ≤ b − a` and `r ≤ b − a − f` hold.

Prove the two directions separately, and say in each step where a subtraction could stop at 0
and why it does not. One hint on the shape: in the direction from the three comparisons to the
sum, the first comparison is what lets you write `b` as `a + (b − a)`.

## 2. Why the fix never wraps

Your `safeTransfer` compares at 64 bits. For each `UInt64` subtraction it computes (for the
reference shape: `bal - amount`, then `bal - amount - fee`), say in one or two sentences why its
true result is never below 0 whenever that result decides the answer, so the word holds the true
difference. Name the comparison that guarantees it, and say why a wrapped difference does no harm
when that comparison fails: what does the `&&` return then, whatever the later comparison says?

Then say what the second subtraction would return for `bal = 100`, `amount = 50`, `fee = 60` if
nothing compared `fee` with `bal - amount` first, and why the check would then approve. Work it
out with the rule for wrapping (the true result modulo `2 ^ 64`), not with Lean.

## 3. What the theorem does not say

`safeTransfer_iff` is proved for every input. In two or three sentences, name two things about a
real wallet that it does not establish. For example, think about what happens between the check
and the debit, and about where `bal`, `amount`, `fee` and `reserve` come from.
