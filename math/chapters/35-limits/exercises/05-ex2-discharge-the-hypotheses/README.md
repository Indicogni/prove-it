---
id: 35-05-ex2
tier: core
minutes: 12
lesson: 35-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Discharge the hypotheses

Monotone convergence, `tendsto_atTop_ciSup`, has two hypotheses: the sequence never goes down, and the set of its values has an upper bound. The file supplies the rising sequence `0, 1, 4/3, 3/2, …` (the term with index `n` is `2n / (n + 1)`), the bridge of lesson 35-04, a proof of the first hypothesis (`rise_mono`) and a proof that the sequence tends to 2 (`rise_tendsTo_two`).

1. `rise_bdd` (GAP `g1`): prove the second hypothesis, `BddAbove (Set.range rise)`.
2. `rise_sup` (GAP `g2`): prove that the least upper bound `⨆ n, rise n` is 2, by monotone convergence.

`rise_sup` must use the card's theorem, `tendsto_atTop_ciSup`; the grader requires that name. The order characterisation of the supremum and the lemmas that compare limits with bounds, which skip the theorem, are refused. Neither proof needs an absolute value.

The file is `math/chapters/35-limits/exercises/05-ex2-discharge-the-hypotheses/DischargeTheHypotheses.lean`.

Done when: `./prove check 35-05-ex2` prints "goal met: pass".
