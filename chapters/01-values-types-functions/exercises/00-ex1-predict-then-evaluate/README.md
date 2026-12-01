---
id: 01-00-ex1
tier: warm-up
minutes: 5
lesson: 01-00
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Predict, then evaluate

Five expressions on `Nat` (the natural numbers 0, 1, 2, …) and `Int` (the integers). For each one, predict its value with the two rules of lesson 01-00: `Nat` subtraction stops at zero, and division rounds down. Then write the value as a plain number. You write five numbers and no proof.

1. Read the doc comment above each GAP: it names the expression whose value is wanted (`(10 : Nat) - 25`, `(10 : Int) - 25 + 30`, `(10 : Nat) - 25 + 30`, `29 / 10` and `average 9 4`). Write your prediction for each on paper first.
2. In each GAP, replace `sorry` with your number, and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Only the GAP regions are yours; `./prove check` refuses an edit anywhere else.
3. Write the number itself; the check refuses a copy of the expression, because the point is that you work out the value. A negative number cannot be a `Nat`, and Lean says so if you try one.
4. Run the check below. If a hidden check fails, its line names the expression: work it out again with the two rules.

What the hidden checks evaluate: each of your five numbers is compared with the value Lean computes for the expression its doc comment names.

Repo path: `chapters/01-values-types-functions/exercises/00-ex1-predict-then-evaluate/FastPredictions.lean`

Done when: `./prove check 01-00-ex1` prints "goal met: pass".
