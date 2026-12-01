---
id: 12-02-st
tier: read-state
minutes: 6
lesson: 12-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A proof about nobody

A teammate's refund rule: a claim under 20 is small (`hSmall`), a claim over 30 needs review (`hReview`), and the refund is twice the claim (`hRefund`). They proved that a small claim that needs review gets no refund. Read the proof state of `small_review_refund` in the file below, one step at a time:

```sh
./prove goals chapters/12-honest-statements/exercises/02-st-a-proof-about-nobody/NobodysRefund.lean
```

In your editor, put the cursor at the end of each line of the proof to see the state after it. Each step ends with an anchor, `-- @at s1` and so on.

1. In `ANSWERS.toml`, under `first_false_goal`, write the anchor of the step after which the goal is `False` for the first time. Then say in `NOTES.md` why `exfalso`, a CHOICE that can turn a provable goal into an unprovable one, loses nothing here.
2. Before you run `./prove check`, decide which hypothesis the unused-variable linter will name, and write it under `linter_names`. Then run the check and compare.
3. Prove `small_review_clash`: the two hypotheses that clash give `False` without the third.

File: `chapters/12-honest-statements/exercises/02-st-a-proof-about-nobody/NobodysRefund.lean` and `ANSWERS.toml` beside it

Done when: `./prove check 12-02-st` prints "goal met: pass".
