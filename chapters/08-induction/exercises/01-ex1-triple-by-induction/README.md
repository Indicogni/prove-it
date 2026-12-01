---
id: 08-01-ex1
tier: warm-up
minutes: 5
lesson: 08-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Triple by induction

`triple` adds 3 once per step down to 0, the way `double` adds 2. The theorem `triple_eq` says `triple n = 3 * n` for every `n`. The proof is set up for you: `induction n with` splits it into a zero case and a step case, and the zero case is done by `rfl`.

1. Put the cursor on the `sorry` line and read the Infoview. It shows the step case: a number `k`, the induction hypothesis `ih` (the claim for `k`), and the goal (the claim for `k + 1`).
2. Replace `sorry` with the step. Make the goal mention `triple k`, the term `ih` talks about; then use `ih`; then finish the arithmetic. Write one tactic per line.
3. Delete the `-- GAP` marker on the line you replaced.

File: `chapters/08-induction/exercises/01-ex1-triple-by-induction/Triple.lean`

Done when: `./prove check 08-01-ex1` prints "goal met: pass".
