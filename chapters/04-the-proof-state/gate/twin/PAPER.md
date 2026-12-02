<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 04 twin paper item: a common divisor of three, forward and backward

This part is graded by you, against "04-gate-twin paper rubric" in
`chapters/04-the-proof-state/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric.

## 1. Fill in the blanks

The claim: if `d ∣ a`, `d ∣ b`, `d ∣ c` and `a + b + c > 0`, then `d` divides `a + b + c` and
`d ≤ a + b + c`. This is the theorem `sum_forward` of `DivisorFacts.lean`.

> **Proof.** Let `d`, `a`, `b` and `c` be natural numbers. Assume `d ∣ a`, `d ∣ b`, `d ∣ c` and
> `a + b + c > 0`. We show `d ∣ a + b + c` and `d ≤ a + b + c`.
>
> (a) Since `d ∣ a` and `d ∣ b`, a common divisor divides the sum, so \_\_\_\_\_\_\_\_\_\_\_\_.
> (b) From (a) and `d ∣ c`, \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_.
> (c) \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_
> (which facts, and what they give).
> Together, (b) and (c) are the claim. ∎

Write the missing pieces of (a), (b) and (c). Then say which fact the proof uses twice, and why
proving it once, before the split, saves work.

## 2. The same proof, backward

Each sentence above works forward, like `have`. Rewrite the proof of `d ≤ a + b + c` alone so
that it works backward from the goal: start with "Since a divisor of a positive number is at most
that number, and `a + b + c > 0`, it suffices to show `d ∣ a + b + c`." Continue until every
remaining claim is a hypothesis. Then say which sentence of your backward proof matches the Lean
line `suffices hsum : d ∣ a + b + c by exact Nat.le_of_dvd hpos hsum`, and which matches the line
that proves `d ∣ a + b + c` after it.

## 3. A step that cannot be taken back

The teammate's attempt at `dvd_end_now` (in `chapters/04-the-proof-state/demos/TwinStuckSuffices.lean`)
reads, in words: "Since `e ∣ d`, it suffices to show `a ∣ e`." That sentence is correct: `a ∣ e`
and `e ∣ d` would give `a ∣ d`. In two or three sentences, say why the proof is still stuck
after it, give numbers that make every hypothesis true and `a ∣ e` false, and say what a reader of
a paper proof should check before accepting a sentence of the form "it suffices to show X".
