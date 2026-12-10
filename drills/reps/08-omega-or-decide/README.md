---
id: rep-08
tier: rep
minutes: 10
lesson: 10-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# rep-08: omega or decide

**The skill.** Two deciders, two territories (lesson 10-02). `omega` proves linear arithmetic over `Nat` and `Int` with variables: sums, differences, multiplication by a numeral, `/` and `%` by a numeral. It does not multiply two variables. `decide` evaluates a claim that has no free variables, including a bounded `∀ n < 12, …`, by computing it, so it handles `n * n` once `n` runs over a finite range. Picking the right one before trying is the skill; a wrong pick costs a red line and a reread. On paper: "by linear arithmetic" against "by checking the twelve cases".

**The task.** `ClockTriage.lean` has four theorems. Each GAP takes exactly one tactic, `omega` or `decide`: the grader checks that it is one tactic, and switches off every other tactic that could close these goals on its own (`exact`, `apply`, `rw`, `simp`, `grind`, `rfl`, `trivial`, the native deciders and the like). Write your four choices down first, with a reason each, then check them.

File: `drills/reps/08-omega-or-decide/ClockTriage.lean`

Done when: `./prove check rep-08` prints "goal met: pass".
