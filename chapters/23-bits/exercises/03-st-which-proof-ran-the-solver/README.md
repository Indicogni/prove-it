---
id: 23-03-st
tier: read-state
minutes: 6
lesson: 23-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which proof ran the solver

`chapters/23-bits/examples/ThreeFlagProofs.lean` proves three small claims about permission flags: `flag4_kept` by `decide` on 4-bit words, and `setFlag_zero` and `setFlag_keeps` by `bv_decide` on 64-bit words. All three build with no warning. Read their footprints:

```sh
./prove axioms chapters/23-bits/examples/ThreeFlagProofs.lean
```

or put the cursor on each theorem and use `#print axioms` in a scratch copy. `./prove axioms` prints one line per declaration, `def` lines included; skip those. On each theorem's line, the list after `axioms:` is the footprint, and the bracket after it is the course's verdict against its default allow-list, the standard three. For this file, "outside this file's allow-list" on a theorem is expected: the file was written to show such axioms, and nothing failed.

Before you look, predict each answer from lesson 23-03. Then answer three questions in `ANSWERS.toml`, in this folder, with a theorem's name:

1. `native_axiom`: which theorem's axiom list has an axiom made for that one proof?
2. `no_sat`: one of the two `bv_decide` proofs never called the SAT solver. Which?
3. `shortest`: which theorem has the shortest axiom list?

File: `chapters/23-bits/exercises/03-st-which-proof-ran-the-solver/ANSWERS.toml`

Done when: `./prove check 23-03-st` prints "goal met".
