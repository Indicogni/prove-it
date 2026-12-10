---
id: 42-02-st
tier: read-state
minutes: 6
lesson: 42-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which lemma fired

`chapters/42-proof-engineering/demos/SimpNormalFormClash.lean` is a quota library that tags both `charge_def` and `remaining_charge` with `@[simp]`, and a client theorem, `two_charges`, proved in three steps: `simp`, `simp only [remaining]`, `omega`. Read its proof states:

```sh
./prove goals chapters/42-proof-engineering/demos/SimpNormalFormClash.lean --anchors
```

Or open the file in the editor and put the cursor at the end of each step of `two_charges` in turn.

1. In `ANSWERS.toml`, next to this README, answer the three questions: the lemma the `simp` step rewrote with, the tagged lemma it never used (each as a lemma name without `Quota.`), and the tactic after which `remaining` no longer appears in the goal (copy the tactic, without the comment after it).
2. Prove `remaining_charge_swap` in `WhichLemmaFired.lean`, in the same clashing library, so that the push lemma `remaining_charge` does the work. The grader checks that your proof uses it.

Repo path: `chapters/42-proof-engineering/exercises/02-st-which-lemma-fired/`

Done when: `./prove check 42-02-st` prints "goal met: pass".
