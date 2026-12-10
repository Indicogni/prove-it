---
id: rep-09
tier: rep
minutes: 15
lesson: 09-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-09: termination_by

**The skill.** Lean accepts a recursive definition only when it can see that the recursion stops. For a call on a smaller piece of the input (the tail of a list), or on a number that a comparison in an `if` bounds, it finds the reason itself. For a call on `w % h` it does not, and it asks for a measure that decreases, `termination_by h`, and a proof that it does at each call, `decreasing_by` (lesson 09-03). On paper: "the height goes down at every cut, because a remainder is smaller than the divisor".

**The task.** In region `s1` of `SquareCuts.lean`, write `squares w h` as the docstring says, with an `if` on `h = 0` and one recursive call. Add `termination_by` with the measure, and `decreasing_by` with the proof: the goal it shows is `w % h < h`, with `¬h = 0` among the hypotheses, and the library lemma `Nat.mod_lt` says that a remainder is below a divisor above 0. That hypothesis has no name you can type, so prove `0 < h` with `by omega`, which finds it; the named form `if hz : h = 0 then` comes later, in lesson 21-01 on the software branch. Then prove the two theorems; `Nat.div_pos` gives `0 < w / h`. Library lemmas are allowed by name in this rep. Hidden checks compare your `squares` with the course's values on several boards.

Write the definition without `termination_by` first, and read the message: it lists the measures Lean tried and why each failed.

File: `drills/reps/09-termination-by/SquareCuts.lean`

Done when: `./prove check rep-09` prints "goal met: pass".
