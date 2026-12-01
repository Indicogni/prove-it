---
id: CP1-paper
tier: checkpoint
minutes: 20
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 1 paper item: both directions

This part is graded by you, against a rubric you open only after you have written both proofs:
`solutions/checkpoints/CP1-after-07/paper/RUBRIC.md`. Write on paper or in your own notes, in
full sentences, the way you would hand a proof to a person. No tactic names: a reader of a paper
proof has never heard of `omega` or `rfl`. Mathematical symbols are fine once you have said what
they stand for.

A proof you can make Lean accept is not yet a proof you can write for a person, and the other way
round (03-04). This item asks for one of each direction.

## 1. Paper first

Prove:

> Every positive natural number has a multiple that is larger than it: for every natural number
> n with n > 0, there is a natural number m such that n divides m and n < m.

"n divides m" means m = n · c for some natural number c (03-04). Write the proof you would give a
colleague. Say what is arbitrary, what you choose and in terms of what, why each of the two
properties holds, and where the hypothesis n > 0 is used. Then say in one sentence why the claim
is false without that hypothesis.

## 2. Lean first

This Lean proof builds. A retry schedule `s` repeats every 3 retries; then it repeats every 6.

```lean
theorem repeats_every_six (s : Nat → Nat) (h : ∀ n : Nat, s (n + 3) = s n) (a : Nat) :
    s (a + 6) = s a :=
  calc s (a + 6) = s (a + 3 + 3) := by rfl
    _ = s (a + 3) := h (a + 3)
    _ = s a := h a
```

Translate it into a paper calculation: one line per link, each with its reason in words (07-05).
Two of the reasons are uses of the hypothesis: say at which value each one is used, and why the
first is not at `a`. The first reason is `rfl`, which Lean checks by computing; say what fact
about numbers a reader needs instead.

## 3. One sentence each

What did proof 1 ask of you that a Lean proof would have checked for you, and what did proof 2
ask of you that the Lean proof let you leave unsaid?
