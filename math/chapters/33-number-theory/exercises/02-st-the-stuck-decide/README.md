---
id: 33-02-st
tier: read-state
minutes: 6
lesson: 33-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The stuck decide

A teammate copied Euclid's algorithm, with its measure and the proof that the measure shrinks, and ran `#eval euclid 30 12`. It printed 6. They then tried to prove `euclid 30 12 = 6`, first with `decide`, then with `rfl`, and Lean refused both. Their attempt is `math/chapters/33-number-theory/demos/EuclidStuckAttempt.lean`. Read its messages: open it in your editor and look at the red underlines, or run

```sh
./prove check math/chapters/33-number-theory/demos/EuclidStuckAttempt.lean
```

Before you look, predict: does `rfl` do better than `decide`? Then write in `ANSWERS.toml`, between the quotes:

1. `first_error_line`: the line number of the first error Lean reports.
2. `stuck_at`: the expression that the first message says reduction got stuck at, copied from the message.
3. `rfl_works`: does the second try, with `rfl`, prove the equation? Write `yes` or `no`, in lower case.

Then open `EuclidByEquation.lean`. The definition of `euclid` is supplied. Prove `euclid_30_12` inside the GAP with a tactic that uses the equation of `euclid`, as lesson 33-02 does for `euclid 252 198`.

Files: `math/chapters/33-number-theory/exercises/02-st-the-stuck-decide/EuclidByEquation.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 33-02-st` prints "goal met: pass".
