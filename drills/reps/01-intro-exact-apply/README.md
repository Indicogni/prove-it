---
id: rep-01
tier: rep
minutes: 10
lesson: 04-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-01: intro, exact and apply

**The skill.** Reading a goal backward. `intro h` moves the left side of an implication into the hypotheses under the name `h`; `apply h` uses a rule `h : A → B` to turn the goal `B` into the goal `A`; `exact e` closes a goal with a term `e` whose type is exactly that goal (lesson 04-03). On paper: "to show the lab opens, it is enough to show the lobby opens, and for that it is enough to have a badge".

**The task.** `BadgeDoors.lean` has three theorems about doors and badges, each a GAP. Prove each with `intro`, `apply` and `exact` only: `assumption` is switched off for this rep, so you name the hypothesis you use. `lab_access` must use `intro` and `apply`; the other two must use `apply`.

Before each step, read the goal in the Infoview and say what the next tactic will leave.

File: `drills/reps/01-intro-exact-apply/BadgeDoors.lean`

Done when: `./prove check rep-01` prints "goal met: pass".
