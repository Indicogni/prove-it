---
id: 01-05-ex2m
tier: core
minutes: 8
lesson: 01-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A formula that passes even tests

A student needed 0 + 1 + … + n and remembered n(n + 1)/2. They expanded it to n²/2 + n/2 and wrote `studentForm n` as `n * n / 2 + n / 2`. On `Nat`, `/` rounds down, and each half is rounded on its own. The student checked the formula at 4 and at 10, and it agreed with `sumTo` both times.

1. Prove `agree_at_4` and `agree_at_10`, the student's two tests. One step after `by` each: `rfl` or `decide`.
2. Find a number `disagreeAt` where `sumTo` and `studentForm` give different values. Compute a few values by hand first, and look at which inputs the student happened to try.
3. In each GAP, replace `sorry` with your answer and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are; only the GAP regions are yours. Write a plain number for `disagreeAt`.
4. Run the check below.

What the hidden check evaluates: `sumTo disagreeAt != studentForm disagreeAt` must be `true` (`!=` is read "is not equal to"). The check also compares the statements of the two tests with the ones supplied.

You can also work in the browser version (the live link on this exercise's card): add `#eval studentForm 5` below the definitions to try inputs. The browser runs the playground's own Lean; the verdict comes from `./prove`.

Repo path: `chapters/01-values-types-functions/exercises/05-ex2m-a-formula-that-passes-even-tests/StudentFormula.lean`

Done when: `./prove check 01-05-ex2m` prints "goal met: pass".
