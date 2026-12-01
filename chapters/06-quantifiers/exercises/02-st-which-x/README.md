---
id: 06-02-st
tier: read-state
minutes: 6
lesson: 06-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which x?

A teammate wrote `all_above_five (x : Nat) (h : x > 5) : ∀ x : Nat, x > 5`, started the proof with `intro x`, and got an error at `exact h`. Their attempt is `chapters/06-quantifiers/demos/ShadowedName.lean`. Run `./prove goals chapters/06-quantifiers/demos/ShadowedName.lean`, or put the cursor at the end of the `intro x` line in the editor and read the Infoview.

1. In `chapters/06-quantifiers/NOTES.md` (written by `./prove notes 06`), under 06-02, answer three questions: which `x` is `h` about after `intro x`; why `exact h` fails; and what the statement claims, read with its bound variable renamed to `y`.
2. In `chapters/06-quantifiers/exercises/02-st-which-x/WhichX.lean`, prove `above_five_renamed`, a version that says what the teammate meant: every number at least `x` is at least 5. Its hypothesis is relaxed from the demo's `x > 5` to `x ≥ 5`, read "at least 5": the intended claim needs only that, and the conclusion `y ≥ 5` uses the same comparison, so one `≤`-chain lemma covers both steps. A theorem with a weaker hypothesis applies in more cases, so it still covers the teammate's.

Done when: `./prove check 06-02-st` prints "goal met: pass".
