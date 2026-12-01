---
id: 01-02-ex1
tier: warm-up
minutes: 5
lesson: 01-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Type first, then value

Five expressions on `Nat` (the natural numbers 0, 1, 2, …) and `Int` (the integers, negatives included). For each one, say its type first, then predict its value with the rules of lesson 01-02: `Nat` subtraction stops at zero, division rounds down, and `%` gives the remainder. Then write the value as a plain number. You write five numbers and no proof.

1. Read the doc comment above each GAP: it names the expression whose value is wanted (`(9 : Nat) - 12 + 20`, `(9 : Int) - 12 + 20`, `17 / 5`, `17 % 5` and `100 / 7 * 7 + 100 % 7`). For each, write its type and your predicted value on paper first. The same numbers on two types are not the same computation.
2. In each GAP, replace `sorry` with your number, and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Only the GAP regions are yours; `./prove check` refuses an edit anywhere else.
3. Write the number itself; the check refuses a copy of the expression, because the point is that you work out the value. Every answer here is 0 or more.
4. Run the check below. If a hidden check fails, its line names the expression: read its type again, then its value.

What the hidden checks evaluate: each of your five numbers is compared with the value Lean computes for the expression its doc comment names.

Repo path: `chapters/01-values-types-functions/exercises/02-ex1-type-then-value/TypeThenValue.lean`

Done when: `./prove check 01-02-ex1` prints "goal met: pass".
