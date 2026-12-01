---
id: CP1-transfer
tier: checkpoint
minutes: 5
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 1: two questions first

Answer these two before anything else in the checkpoint. You have met both questions before, in
other words; this time nothing reminds you where.
Nothing records your answers: they are for you, to see what stayed with you after a few weeks.
Write a letter and a confidence (50 %, 70 % or 90 %) for each, then open
`solutions/checkpoints/CP1-after-07/transfer/ANSWERS.md`.

---

**1.** A load balancer sends request `k` to queue `k % 4` (the remainder of `k` on division by
4). A teammate writes the capacity rule `∃ t : Nat, ∀ k : Nat, k % 4 < t` and says: "Swapping it
to `∀ k : Nat, ∃ t : Nat, k % 4 < t` changes nothing; both say the queue numbers stay small."
What do you answer?

- A. They are right: here the two versions say the same thing.
- B. The version with `∃` first is false: no single `t` beats the queue number of every `k`,
  because `k` can be as large as you like.
- C. Both versions hold here, but they say different things: the `∃` first one promises one `t`,
  such as 4, for every `k`; the other lets each `k` have its own `t`.
- D. Neither version holds: `k % 4` grows with `k`.

---

**2.** A rate limiter ships the rule: "if a timeout of `t` seconds covers the wait before retry 1,
it covers the wait before retry 0", that is, `Covers t (s 1) → Covers t (s 0)`. Which statement
follows from the rule, for every `t` and every schedule `s`?

- A. `¬ Covers t (s 0) → ¬ Covers t (s 1)`: if the timeout misses retry 0, it misses retry 1.
- B. `¬ Covers t (s 1) → ¬ Covers t (s 0)`: if the timeout misses retry 1, it misses retry 0.
- C. Both: each one negates the two sides of the rule.
- D. Neither: a rule says nothing once one of its sides is false.
