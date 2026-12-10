---
id: 01-03-ex1
tier: warm-up
minutes: 5
lesson: 01-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Functions from functions

The file supplies four functions from lesson 01-03: `double`, `square`, `average` and `twice`. Below them are three new functions, `quadruple`, `fourthPower` and `halfwayFrom10`. Each has its type written for you, `Nat → Nat`, and no parameter: so the body after `:=` must itself be a function of type `Nat → Nat`. You build each one from the supplied functions, with no `+`, `*` or `/` of your own: the check refuses `+`, `*`, `/` and `^` in your answers, so `fun n => n * n * n * n` does not count as building `fourthPower`. A `fun` whose body only applies the supplied functions is fine.

1. Read the doc comment above each GAP: it says what the new function computes.
2. For each one, ask: which supplied function does most of the work, and what do I give it? Giving a function some of its arguments leaves a function that waits for the rest.
3. In each GAP, replace `sorry` with your function, and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Only the GAP regions are yours; `./prove check` refuses an edit anywhere else.
4. To try an answer first, use the browser version (the live link in the lesson's PRACTICE section) and add a line such as `#eval quadruple 5` before `end BuildFunctions`.
5. Run the check below.

What the hidden checks evaluate: each new function at two or three inputs, compared with the number it should give there (four times the input, the input to the fourth power, the average of 10 and the input rounded down).

Repo path: `chapters/01-values-types-functions/exercises/03-ex1-functions-from-functions/BuildFunctions.lean`

Done when: `./prove check 01-03-ex1` prints "goal met: pass".
