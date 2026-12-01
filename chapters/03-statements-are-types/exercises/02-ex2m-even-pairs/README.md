---
id: 03-02-ex2m
tier: core
minutes: 8
lesson: 03-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Even pairs

Parity, with `IsEven` defined by recursion as in the lesson. Lean computes `IsEven (n + 2)` to `IsEven n`, so a proof of `IsEven n` is also a proof of `IsEven (n + 2)`. Fill both GAPs, each with one term (or `by exact` and the term).

1. `step_pair`: prove `IsEven n → IsEven (n + 2) ∧ IsEven n`. The proof is a function: it takes a proof `h` of `IsEven n` and returns a pair.
2. `swap_steps`: from `hn : IsEven n` and `hm : IsEven m`, prove `IsEven (m + 2) ∧ IsEven (n + 2)`. Check which hypothesis each half needs; the order of the pair follows the goal.

`trivial` is turned off for this item, so that the pairs are yours to build.

Each theorem has a **witness** at the end of the file: the theorem applied to concrete numbers, with each hypothesis proved there. It shows the hypotheses can all hold at once, and `./prove check` proves it once your proofs are done.

This is the math variant. The code variant, 03-02-ex2, practises the same skill on an HTTP client's retry rules; do either.

Repo path: `chapters/03-statements-are-types/exercises/02-ex2m-even-pairs/EvenPairs.lean`

Done when: `./prove check 03-02-ex2m` prints "goal met: pass".
