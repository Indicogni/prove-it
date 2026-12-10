---
id: rep-03
tier: rep
minutes: 10
lesson: 06-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-03: obtain, exists and refine

**The skill.** An `∃` in a hypothesis is a sealed box: `obtain ⟨x, hx⟩ := h` opens it and gives you the witness `x` and its property `hx` (lesson 06-03). An `∃` in the goal asks you for a witness: `exists t` names it and leaves the property, and `refine ⟨t, ?_⟩` does the same while letting you build a bigger answer with holes `?_` for the parts still to prove (lesson 06-04). On paper: "let `x` be such a desk; then `x + 1` works, because …".

**The task.** `DeskBookings.lean` has three theorems. Each GAP opens an `∃` with `obtain` (the grader requires it) and proves an `∃`; `two_hops` must also use `refine`. Before you name a witness, say which value it is and why.

File: `drills/reps/03-obtain-exists-refine/DeskBookings.lean`

Done when: `./prove check rep-03` prints "goal met: pass".
