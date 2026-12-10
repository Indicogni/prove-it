---
id: 45-05-ex3
tier: stretch
minutes: 15
lesson: 45-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Settle three implications

The Equational Theories Project asked one question millions of times: does this law imply that one, in every magma? Here are three such questions about three laws: `LeftProj` (`op x y = x`), `Comm` (`op x y = op y x`) and `Idem` (`op x x = x`, idempotence: combining an element with itself gives it back).

Each question comes as a pair of slots: the implication, for every magma, and its negation. Exactly one slot of each pair is true. Prove that one, and leave the other as shipped, with its `-- GAP` marker.

1. Pair 1, `idem_comm` or `idem_comm_neg`: does idempotence imply commutativity?
2. Pair 2, `leftProj_idem` or `leftProj_idem_neg`: does the left-projection law imply idempotence?
3. Pair 3, `comm_idem` or `comm_idem_neg`: does commutativity imply idempotence?

Before you write a line, decide each pair on paper. An implication is proved from the law alone, for every `α` and every `op`. A refutation needs one magma that meets the first law and breaks the second; a magma on `Bool` is enough when one exists, and you can write its operation inline, as `fun a b => …`, or define it in the `helpers` region. Then the moves of `examples/MagmaLaws.lean` apply: `have` to get the implication's conclusion for your magma, `revert`, `unfold`, `decide`.

The file is `chapters/45-proofs-in-an-ai-world/exercises/05-ex3-settle-three-implications/SettleThreeLaws.lean`.

Done when: `./prove check 45-05-ex3` prints "goal met: pass".
