---
id: 01-05-ex1
tier: warm-up
minutes: 5
lesson: 01-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Four tests, two tactics

Four tests of the supplied functions `double`, `sumTo` and `average`, each written as a theorem. The statements are given and locked; you write each proof, one step after `by`.

1. Read each theorem's statement and say it aloud: "`double 21` equals 42", "10 is less than `sumTo 5`", and so on.
2. In each GAP, replace `sorry` with one tactic, `rfl` or `decide`, and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Only the GAP regions are yours; `./prove check` refuses an edit anywhere else.
3. Try `rfl` first. Where Lean refuses it, read the message, then use `decide`. One of the four is not an equation. The check asks for `rfl` on each of the three equations: `decide` would close them too, but the exercise is about telling the two apart.
4. Run the check below. If a proof fails, the message names the line and the tactic.

There are no hidden checks: the four theorems are the tests, and the check also reads which tactic closes each one. The check compares each statement with the one supplied, so you cannot change what is being tested.

You can also work in the browser version (the live link on this exercise's card); the browser runs the playground's own Lean, and the verdict comes from `./prove`.

Repo path: `chapters/01-values-types-functions/exercises/05-ex1-four-tests-two-tactics/FourTests.lean`

Done when: `./prove check 01-05-ex1` prints "goal met: pass".
