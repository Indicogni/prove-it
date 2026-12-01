---
id: 06-05-st
tier: read-state
minutes: 6
lesson: 06-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# One timeout for all

`chapters/06-quantifiers/demos/ConstantTimeout.lean` tries to prove that every request has a timeout at least as large as its cost, `∀ r : Nat, ∃ t : Nat, r ≤ t`, and stops at a `sorry`. Read its proof state after each step:

```sh
./prove goals chapters/06-quantifiers/demos/ConstantTimeout.lean
```

In your editor, put the cursor at the end of the `intro r` line, then at the end of the `exists 300` line.

1. In `chapters/06-quantifiers/NOTES.md` (run `./prove notes 06` if it is missing), under 06-05, write: after which step could no tactic finish the proof, one value of `r` that shows the goal there is false, and why the witness had to be written in terms of `r`. Use the words of figure I14: which names existed when the witness was chosen?
2. Prove the starter's statement, a stricter requirement: every request gets a timeout with 50 milliseconds of headroom, `r + 50 ≤ t`.

File: `chapters/06-quantifiers/exercises/05-st-one-timeout-for-all/OneTimeoutForAll.lean`

Done when: `./prove check 06-05-st` prints "goal met: pass".
