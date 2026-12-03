---
tier: checkpoint
minutes: 30
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 2, paper item: the count of alerts

This part is graded by you, against `solutions/checkpoints/CP2-after-12/paper/RUBRIC.md`. Write your answers on paper or in your own notes first, then open the rubric. A proof written in sentences is the form in which you will explain a result to a colleague, a reviewer or a student, and writing one is a different skill from getting Lean to accept one: you have to say what Lean's state shows you without being asked.

The definition is the one supplied in states task 1:

```lean
/-- The number of readings above 100, one call per reading. -/
def countAbove (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | x :: rest => if 100 < x then countAbove rest + 1 else countAbove rest
```

`xs.length` is the number of readings of `xs`: 0 for the empty log, and one more than `rest.length` for `x :: rest`.

## 1. The proof, in prose

The claim: for every log `xs`, `countAbove xs ≤ xs.length`. The count of alerts is never more than the number of readings.

Write a proof by induction on the log, in six to twelve sentences. Say what you prove in the base case and why it holds, naming the equation of each definition you use. In the step, for a log `x :: rest`, say what the induction hypothesis gives you, then split on the comparison in the definition and show the bound in each branch. Use words for the steps that `omega` or `simp` would do silently in Lean ("adding 1 to both sides keeps the inequality").

## 2. What the statement does not say

1. Name a wrong `countAbove` that also satisfies the claim of part 1, and say in one sentence why the dashboard would show a wrong number with it.
2. A teammate adds two properties: if every reading of `xs` is above 100, then `countAbove xs = xs.length`; and if no reading of `xs` is above 100, then `countAbove xs = 0`. Does your wrong function of 2.1 still satisfy all three properties? Then: do the three together rule out every wrong count? If not, give a wrong function that meets all three and a log where it gives the wrong number.
3. A different function: `latest xs` returns the newest reading of a log, the last one, and 0 for the empty log. A teammate states `∀ xs, latest xs ∈ xs`: the newest reading is one of the readings. For which log is it false, why, and which hypothesis repairs it?
