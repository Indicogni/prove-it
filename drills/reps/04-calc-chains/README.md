---
id: rep-04
tier: rep
minutes: 10
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-04: calc chains

**The skill.** A `calc` block writes a chain of equalities and inequalities the way it is written on paper, `a = b = c ≤ d`, with a reason after each link (lesson 07-05). Lean then joins the links: `=` with `=` gives `=`, and `≤` with `<` gives `<`. A wrong link fails on its own line, which makes a long computation quick to repair.

**The task.** `UnitChains.lean` has two theorems; prove each with one `calc` (the grader requires it). `omega`, `simp` and `decide` are switched off, so each link's reason is a hypothesis, a rewrite with one equation, or `rfl` for arithmetic on numerals. In `cm_of_km` the three links are written in the GAP comment's order; in `fits_on_shelf` each link is one hypothesis.

File: `drills/reps/04-calc-chains/UnitChains.lean`

Done when: `./prove check rep-04` prints "goal met: pass".
