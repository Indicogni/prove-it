---
id: 34-04-st
tier: read-state
minutes: 6
lesson: 34-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What the sum became

A teammate wants to show that in a graph where every vertex has exactly four neighbours, there are twice as many edges as vertices. They start from the handshake lemma, rewrite its sum with `simp only [h, Finset.sum_const] at hs`, and hand the rest to `omega`, which fails. Read the attempt, `math/chapters/34-combinatorics/demos/FourRegularAttempt.lean`:

```sh
./prove goals math/chapters/34-combinatorics/demos/FourRegularAttempt.lean
```

Or open it in the editor and put the cursor at the end of each tactic line in turn. Compare `hs` immediately before the `omega` line with the goal, and with the atoms that `omega` lists in its message. In that message each letter stands for an `↑(…)`. This `↑` is not lesson 34-01's arrow from a `Finset` to a `Set`: `omega` moves every natural number into ℤ before it reasons, and `↑` marks that cast (lesson 31-02).

1. In `ANSWERS.toml`, next to this README, answer the three questions: the left side of `hs` immediately before the `omega` line, copied as Lean prints it; the full name of the Mathlib lemma that turns `Finset.univ.card` into `Fintype.card V`; and the full name of the lemma that turns `n • b` into `n * b` for natural numbers.
2. Prove `card_edges_of_four_regular` in `FourRegular.lean`. The statement is locked; the moves are yours.

Repo path: `math/chapters/34-combinatorics/exercises/04-st-what-the-sum-became/`

Done when: `./prove check 34-04-st` prints "goal met: pass".
