---
id: rep-10
tier: rep
minutes: 10
lesson: 08-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=rep-NN in the title is the rep\'s ID, not a count -->
# rep-10: cases and induction on a hypothesis built by rules

**The skill.** A hypothesis `h : Paired n` was built by the rules of `Paired`, so `cases h` asks which rule built it and gives one goal per rule that fits (lesson 08-06). When no rule fits, as for `Paired 1`, no goal is left and the proof is done. `induction h` does the same with a hypothesis for each premise built by the same rules, the way an argument by "the last rule used" works on paper.

**The task.** `PairedTickets.lean` has three theorems about `Paired`. `not_paired_one` and `paired_of_add_two` must use `cases` on the hypothesis; `paired_even` must use `induction` on it. `decide` and `grind` are switched off. In `paired_of_add_two`, read the case `cases` leaves: Lean has matched `n + 2` against `m + 2` and knows `m` is `n`.

File: `drills/reps/10-cases-on-a-predicate/PairedTickets.lean`

Done when: `./prove check rep-10` prints "goal met: pass".
