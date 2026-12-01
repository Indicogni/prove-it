---
id: 03-02-ex1
tier: warm-up
minutes: 5
lesson: 03-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Build the pair

Two proofs written as values, each followed by one for you to write. You can write each answer as a term, or as a one-step script `by exact …`.

1. Read the first worked proof, an `example` (a proof without a name): it proves `p ∧ q` with the pair `⟨hp, hq⟩`.
2. Fill GAP g1 in `swapped`. The goal is `q ∧ p`, and the context holds the same `hp : p` and `hq : q`. Build the pair in the order the goal asks for.
3. Read the second worked proof: `fun h => h` proves `p ∧ q → p ∧ q`, because it returns the proof it is given.
4. Fill GAP g2 in `keep`: write the function that proves `p → p`.

`trivial` is turned off for this item, so that the order of the pair is yours to get right.

`swapped` has a **witness** at the end of the file: the theorem applied to `True` and `True`, with `trivial`, the proof of `True`, for each hypothesis. It shows that the hypotheses can hold, and `./prove check` proves it once your answer is done. `keep` has no hypothesis to satisfy, so it needs no witness.

Repo path: `chapters/03-statements-are-types/exercises/02-ex1-build-the-pair/BuildThePair.lean`

Done when: `./prove check 03-02-ex1` prints "goal met: pass".
