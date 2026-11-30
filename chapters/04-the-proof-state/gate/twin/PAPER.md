<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 04 twin paper item: a fork of divisors, forward and backward

This part is graded by you, against "04-gate-twin paper rubric" in
`chapters/04-the-proof-state/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric.

## 1. Fill in the blanks

The claim: if `a ∣ b`, `b ∣ c`, `c ∣ d` and `c ∣ e`, then `a` divides both `d` and `e`. This is the
theorem `dvd_forward` of `DivisorFacts.lean`.

> **Proof.** Let `a`, `b`, `c`, `d` and `e` be natural numbers. Assume `a ∣ b`, `b ∣ c`, `c ∣ d`
> and `c ∣ e`. We show `a ∣ d` and `a ∣ e`.
>
> (a) Since `a ∣ b` and `b ∣ c`, divisibility along a chain gives \_\_\_\_\_\_\_\_\_\_\_\_.
> (b) From (a) and `c ∣ d`, \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_.
> (c) \_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_\_
> (which facts, and what they give).
> Together, (b) and (c) are the claim. ∎

Write the missing pieces of (a), (b) and (c). Then say which fact the proof uses twice, and why
proving it once, before the split, saves work.

## 2. The same proof, backward

Each sentence above works forward, like `have`. Rewrite the proof of `a ∣ d` alone so that it
works backward from the goal: start with "By divisibility along a chain through `c`, it suffices
to show `a ∣ c`." Continue until every remaining claim is a hypothesis. Then say which sentence
of your backward proof matches the Lean line `suffices hac : a ∣ c by exact Nat.dvd_trans hac hcd`,
and which matches the line that proves `a ∣ c` after it.

## 3. A step that cannot be taken back

The teammate's attempt at `dvd_end_now` (in `chapters/04-the-proof-state/demos/TwinStuckSuffices.lean`)
reads, in words: "Since `e ∣ d`, it suffices to show `a ∣ e`." That sentence is correct: `a ∣ e`
and `e ∣ d` would give `a ∣ d`. In two or three sentences, say why the proof is still stuck
after it, give numbers that make every hypothesis true and `a ∣ e` false, and say what a reader of
a paper proof should check before accepting a sentence of the form "it suffices to show X".
