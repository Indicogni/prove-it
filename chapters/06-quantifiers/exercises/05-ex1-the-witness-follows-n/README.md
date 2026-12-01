---
id: 06-05-ex1
tier: warm-up
minutes: 5
lesson: 06-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The witness follows n

Every statement here has the shape `∀ n, ∃ m, …`: first `n` is given to you, then you choose `m`. Because `n` comes first, your witness may be written in terms of `n`.

1. Read the worked theorem `below_successor_of`. After `intro n`, the witness is `n` itself, and `Nat.lt_add_one n` proves `n < n + 1`.
2. Prove `pinned_between`: some `m` is at least `n` and at most `n`. Only one number fits.
3. Prove `two_steps_above`: some `m` is above `n`, and some `k` is above that `m`. You choose two witnesses; the second may use the first.

Write each answer as one `exact ⟨…⟩` line: the witnesses first, then the proofs, in the order the statement lists them. Put the cursor after `intro n` in each theorem to see the goal you are building.

File: `chapters/06-quantifiers/exercises/05-ex1-the-witness-follows-n/FollowsN.lean`

Done when: `./prove check 06-05-ex1` prints "goal met: pass".
