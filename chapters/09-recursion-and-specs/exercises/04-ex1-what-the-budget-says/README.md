---
id: 09-04-ex1
tier: warm-up
minutes: 5
lesson: 09-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What the budget says

`BudgetFacts.lean` has the Collatz count with a budget (`collatzFuel`), the rules `Reaches` for a real step count, and the soundness proof from the lesson with its first case left open. Then three facts about the walk from 12.

1. GAP `g1`: put the cursor on the `sorry` in the case `n ≤ 1` and read the state. What does `h` say about `k`? Take `h` apart with `cases`, then use the rule `Reaches.stop`.
2. GAPs `g2` and `g3`: the count is a structural function, so Lean can run it on fixed inputs inside a proof. Close both facts the same way. One budget is enough for the walk from 12 and the other is one step short.
3. GAP `g4`: prove `Reaches 12 9` with one application of `collatzFuel_sound`. Which budget can you hand it, and which fact proves its hypothesis?

Repo path: `chapters/09-recursion-and-specs/exercises/04-ex1-what-the-budget-says/BudgetFacts.lean`

Done when: `./prove check 09-04-ex1` prints "goal met: pass".
