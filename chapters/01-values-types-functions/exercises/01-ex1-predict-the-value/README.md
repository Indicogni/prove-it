---
id: 01-01-ex1
tier: warm-up
minutes: 5
lesson: 01-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Predict the value

Five arithmetic expressions on natural numbers (0, 1, 2, and so on). For each one, work out its value with the two rules of lesson 01-01: precedence (multiplication before addition, unless parentheses say otherwise) and grouping (a chain of subtractions groups from the left). Then write that value as a plain number. You write five numbers and no proof.

1. Read the doc comment above each GAP: it names the expression whose value is wanted. Draw its tree in your head or on paper, and write your prediction down before you go on.
2. In each GAP, replace `sorry` with your number, and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Only the GAP regions are yours; `./prove check` refuses an edit anywhere else.
3. Write the number itself; the check refuses a copy of the expression, because the point is that you work out the value.
4. Run the check below. If a hidden check fails, its line names the expression: draw its tree again.

What the hidden checks evaluate: each of your five numbers is compared with the value Lean computes for the expression its doc comment names.

Repo path: `chapters/01-values-types-functions/exercises/01-ex1-predict-the-value/PredictValues.lean`

Done when: `./prove check 01-01-ex1` prints "goal met: pass".
