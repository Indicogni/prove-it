---
id: rep-17
tier: rep
minutes: 10
lesson: 40-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
<!-- lint-allow: number reason=rep-NN in the title is the rep\'s ID, not a count -->
# rep-17: cases with an equation

**The skill.** A row of a hall with `n + 1` rows is a `Fin (n + 1)`: a number `r.val` and a proof `r.isLt : r.val < n + 1` that travel together. `cases e` on the expression `r.val` splits on its value, but forgets where the value came from: in the `k + 1` case nothing says that `r.val = k + 1`, so the bound that `r` carries says nothing about `k`. `cases h : e` keeps that fact as a hypothesis `h : r.val = k + 1`, and the bound, the goal and any `match` on `r.val` can then be tied to it (lesson 40-02). On paper: "say row `r` is number `k + 1`; since `r` is below `n + 1`, `k` is below `n + 1` too".

**The task.** `SeatRows.lean` defines `rowName`, which matches on `r.val`. Prove both theorems by `cases hr : r.val with …` (the grader requires `cases`; `split`, `rcases`, `obtain`, `simp_all` and `grind` are switched off). In the `k + 1` case, `r.isLt` and `hr` together bound `k`, and `omega` combines them; in `behind_has_ahead`'s `0` case, `unfold rowName` and a rewrite with `hr` make the `match` compute. Try plain `cases r.val` once and read what `omega` says is missing. Taking `r` itself apart, `cases r with | mk v hv`, then `cases v`, is the other honest route the lesson shows, and is accepted too.

File: `drills/reps/17-cases-with-an-equation/SeatRows.lean`

Done when: `./prove check rep-17` prints "goal met: pass".
