---
id: rep-18
tier: rep
minutes: 10
lesson: 43-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-18: write a macro

**The skill.** When the same few tactics close goal after goal, a macro gives them one name (lesson 43-03). `macro "name" : tactic => `(tactic| …)` defines a new tactic that expands to the tactics after the arrow. Lean expands it before it runs anything, so the kernel still checks the proof that the expansion builds. On paper, it is naming a routine argument once ("by the usual range check") and citing it from then on, except that here every use is still checked in full.

**The task.** In region `s1` of `RangeChecks.lean`, define the tactic `in_range`: it splits a goal `lo ≤ x ∧ x < hi` into two goals and closes each with `omega`. Then prove both theorems with `in_range` alone. Hidden checks also call `in_range` on goals of the same shape that the file does not show.

A tactic block inside the quotation that runs one tactic on every goal is written `t1 <;> t2`, in parentheses.

File: `drills/reps/18-write-a-macro/RangeChecks.lean`

Done when: `./prove check rep-18` prints "goal met: pass".
