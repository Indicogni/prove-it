---
id: rep-02
tier: rep
minutes: 10
lesson: 06-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-02: rcases patterns

**The skill.** One `rcases` with the right pattern takes a nested hypothesis apart in one step (lessons 05-02 and 06-03; `rintro` is the same move inside `intro`). The pattern mirrors the shape: `⟨a, b⟩` for `∧` and `∃`, `a | b` for `∨`, nested as deep as the hypothesis is, and `_` for a piece you will not use. The `∨` pattern leaves two goals, one per side, the way a proof on paper says "in the first case … in the second case …".

**The task.** `ShippingLabels.lean` has three theorems; each hypothesis is a nested `∧`, `∨` or `∃`. In each GAP, use exactly one `rcases` on the hypothesis, with a pattern that names every piece you need, then finish. The grader requires an `rcases` in each proof.

Write the pattern from the hypothesis's shape before you run anything, then check the goals the Infoview shows against what you expected.

File: `drills/reps/02-rcases-patterns/ShippingLabels.lean`

Done when: `./prove check rep-02` prints "goal met: pass".
