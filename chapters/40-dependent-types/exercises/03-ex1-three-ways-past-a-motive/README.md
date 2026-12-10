---
id: 40-03-ex1
tier: warm-up
minutes: 6
lesson: 40-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Three ways past a motive

Three goals, one for each kind of dependency in lesson 40-03, where a dependency blocks the obvious move: `rw [h]` in two of them, `cases xs` in the third. The statements and the witnesses are written for you; each proof starts from a blank.

1. `same_slot`: two slots of the same batch, `⟨i, hi⟩` and `⟨j, hj⟩`, with `h : i = j`, hold the same reading. Here a proof mentions `i`.
2. `doubled_length`: a batch of `n` readings with `h : n = 3`, listed twice in a row, lists 6. Here `n` hides in the type of `xs`.
3. `paired_nonempty`: a batch of two readings for each of `n` sensors, with at least one sensor, lists at least one reading. Here the length of `xs` is `2 * n`, an expression. This proof must use `generalize`.

`simp_all` and `grind` are turned off in this item: they close the goals without showing which move meets which dependency.

File: `chapters/40-dependent-types/exercises/03-ex1-three-ways-past-a-motive/ThreeWays.lean`

Done when: `./prove check 40-03-ex1` prints "goal met: pass".
