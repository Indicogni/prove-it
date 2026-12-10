---
id: 44-04-st
tier: read-state
minutes: 6
lesson: 44-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# What the reifier read

`chapters/44-writing-tactics/demos/ReifyReadings.lean` proves three statements with `decide_prop` and prints the term each proof is: `sound`, applied to the list of atoms, the formula and `Eq.refl true`. The atom list is the reader's table, in the order the reader met the atoms. Before you open the file, predict each table from the statement alone; then read the pinned `#print` output under `-- The terms decide_prop built.`

1. In `ANSWERS.toml` beside this README, answer the five questions between the quotes.
2. In `ReifierReadings.lean`, prove `twice_by_hand`, the statement of `twice`, by writing the term `decide_prop` built for it, with `rfl` as the last argument. The file has no tactic and no `import Lean`; it supplies the same formula type, decider and soundness theorem.

File: `chapters/44-writing-tactics/exercises/04-st-what-the-reifier-read/ReifierReadings.lean`, with `ANSWERS.toml` beside it.

Done when: `./prove check 44-04-st` prints "goal met: pass".
