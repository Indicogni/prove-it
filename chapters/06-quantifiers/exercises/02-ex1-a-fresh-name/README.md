---
id: 06-02-ex1
tier: warm-up
minutes: 5
lesson: 06-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A fresh name

Each statement in this file has a parameter before the colon and a number bound by `∀` after it. They are two different numbers. The first theorem, `le_ten_and_refl`, is worked for you: `intro m` gives the bound number a fresh name, so nothing in the state is hidden.

1. `refl_and_succ`: the supplied `intro k` reuses the parameter's name. Put the cursor after it and read the state: the parameter is now shown as `k✝`, and the goal's first half is about it. You cannot type `k✝`. Write the line that proves both halves; a `_` that Lean fills from the goal (lesson 03-03) can stand for a number you cannot name.
2. `succ_and_refl`: write the `intro` yourself. Introduce the bound number under a name that is not already in the state, so that both numbers keep names you can type, then prove both halves. This step is practice in naming for a reader, not a graded skill: the grader passes any name, even `_`, because Lean can fill both numbers from the goal. Step 1 is the graded read.

The file is `chapters/06-quantifiers/exercises/02-ex1-a-fresh-name/FreshNameWarmup.lean`.

Done when: `./prove check 06-02-ex1` prints "goal met: pass".
