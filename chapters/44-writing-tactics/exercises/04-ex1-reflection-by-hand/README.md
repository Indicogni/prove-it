---
id: 44-04-ex1
tier: warm-up
minutes: 5
lesson: 44-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Reflection by hand

`ReflectByHand.lean` holds the reflection development of lesson 44-04 with no tactic and no `import Lean`: the type `Formula`, its readings `Formula.eval` (into `Prop`) and `Formula.evalB` (into `Bool`), the decider `Formula.taut`, and the soundness theorem `sound`. You play the part of the tactic: you read each statement as a formula yourself, and Lean evaluates the decider.

1. In GAP `g1`, prove `peirce_by_hand`. Write `sound`, then the list of atoms `[p, q]`, then the `Formula` value of the statement (atom 0 stands for `p`, atom 1 for `q`), then `rfl`.
2. In GAP `g2`, prove `curry_by_hand` the same way, with three atoms.
3. Before you check, predict what Lean says if you swap two atoms in the list, or write a formula that is false in some row. Then try one of them and read the message.

The check asks that both proofs use `sound`. It cannot tell whether `sound` is what does the work, so write each proof as the single application of `sound` that the lesson shows: a proof that does not go through the decider practises something else. Peirce's law is a classical tautology with no constructive proof; through `sound` it is one line like any other.

File: `chapters/44-writing-tactics/exercises/04-ex1-reflection-by-hand/ReflectByHand.lean`

Done when: `./prove check 44-04-ex1` prints "goal met: pass".
