---
id: 34-05-st
tier: read-state
minutes: 6
lesson: 34-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Count the cases

A teammate wanted to check a counting fact for row 3: choose `k` of 3 things, put the chosen ones in a row and the others in a row, and you get every ordering of all 3 things. In Lean: `(3 : ℕ).choose k * k.factorial * (3 - k).factorial = (3 : ℕ).factorial` for `k` in `Finset.range 4`. Their draft is `math/chapters/34-combinatorics/demos/FourCasesDraft.lean`. It first shows that `decide` alone refuses the claim, then splits `hk` with `fin_cases` and leaves one case as `sorry`.

Open the draft and put the cursor at the end of the `fin_cases hk` line, then on each `·` line. (Without an editor: `./prove goals math/chapters/34-combinatorics/demos/FourCasesDraft.lean` prints every step's goals.)

1. In `ANSWERS.toml`, under `goals`, write how many goals are open right after `fin_cases hk`.
2. Under `third_value`, write the number that stands where `k` stood in the third goal.
3. Under `free_variable`, write the name of the variable that stopped `decide` before the split.
4. In `CountTheCases.lean`, write the whole proof: split `hk`, then close every goal it leaves. The proof must use `fin_cases`. Delete the `-- GAP` marker.

Repo path: `math/chapters/34-combinatorics/exercises/05-st-count-the-cases/`

Done when: `./prove check 34-05-st` prints "goal met: pass".
