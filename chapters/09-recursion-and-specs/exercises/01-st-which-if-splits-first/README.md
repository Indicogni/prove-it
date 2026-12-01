---
id: 09-01-st
tier: read-state
minutes: 8
lesson: 09-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which `if` splits first

A shop charges `5` for shipping below a total of `50`, and gives a discount of `10` from a total of `100`. `cost_extras_le` in the file below says the two together never exceed `10`. Its proof is complete, with an anchor at the end of each line (`-- @at r1` and so on). After `unfold`, the goal holds two `if`s with different tests, so the proof splits twice.

Read the proof state at every anchor: open the file and put the cursor at the end of each line, or run

```sh
./prove goals chapters/09-recursion-and-specs/exercises/01-st-which-if-splits-first/ShippingSplit.lean:LINE
```

with `LINE` replaced by the line number of the anchor you are reading (the line that ends `-- @at r2`, for example). Without `:LINE` the command prints only how many goals each step leaves, not the goals themselves.

Then:

1. In `ANSWERS.toml`, under `first_test`, write the number that the test of the first `split` (anchor `r2`) compares `total` with.
2. Under `impossible_case`, write the anchor of the `omega` that closes the case whose two hypotheses cannot both hold.
3. In `chapters/09-recursion-and-specs/NOTES.md`, under 09-01, write in one sentence why `split` chose that `if` first.
4. Prove `free_shipping`: a total that earns the discount also ships free.

Files: `chapters/09-recursion-and-specs/exercises/01-st-which-if-splits-first/ShippingSplit.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 09-01-st` prints "goal met: pass".
