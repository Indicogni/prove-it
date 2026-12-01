---
id: 03-03-ex2
tier: core
minutes: 8
lesson: 03-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The status table

An HTTP client keeps a small table of facts about status codes. `isSuccess code` is `true` for the success codes, 200 to 299. The helper `ok_200` is a hole, and the supplied theorem `table_ok` is built on it. After the supplied facts `ok_204` and `not_ok_404`, the line `attribute [irreducible] isSuccess` tells Lean to stop unfolding `isSuccess` by itself: from there on, `by rfl` and `decide` no longer compute `isSuccess 404`, and the named facts are the only way to reach it.

1. Before you change anything, run `./prove axioms chapters/03-statements-are-types/exercises/03-ex2-status-table/StatusTable.lean`. Find the line for `table_ok`. Its proof has no `sorry` of its own. Note what the line says.
2. Fill g1: prove `ok_200`. It is a computation on fixed values, so run it inside the proof, as `ok_204` does.
3. Fill g2: prove `table_and_404`, the whole table. Its left half is exactly the statement of `table_ok`, and its right half is exactly the statement of `not_ok_404`, so build one pair from those two names. Computing will not work here: try `by rfl` in the right half once, and read the message.
4. Run `./prove axioms` on the file again, and compare the line for `table_ok` with step 1.

In a GAP, close a goal like `ok_200` with the tactic: write `by rfl`, not the term `rfl`, and not `exact rfl` either.

The file is `chapters/03-statements-are-types/exercises/03-ex2-status-table/StatusTable.lean`. A math variant of the same skill is `03-03-ex2m`; do either.

Done when: `./prove check 03-03-ex2` prints "goal met: pass".
