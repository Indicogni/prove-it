---
id: 30-mx
tier: mixed
minutes: 15
lesson: 30-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# A sequence that never decreases

A sequence of real numbers is a function `f : ℕ → ℝ`: `f 0` is the first term, `f 1` the next,
and so on. The hypothesis `h` says that no step goes down: each term is at most the one after it.
The claim is that then no term is below the first one, however far along you go.

1. Read `never_decreases` in the file and say the claim in words for `n = 3`: which inequalities
   from `h` do you chain, and in what order?
2. Prove it for every `n`. Plan the proof before you type: what kind of statement is the goal,
   what does a proof of it for `n + 1` need from the case `n`, and which two facts about `≤` do
   you need along the way? Their Mathlib names follow the naming convention you have read.
3. Delete the `-- GAP` marker when you are done. The witness below the theorem, which applies it
   to the sequence `0, 1, 2, …`, must keep passing.

The check requires a proof by `induction`: Mathlib also has lemmas that prove the whole claim in
one line from `h`, and this item is about building it yourself.

File: `math/chapters/30-meeting-mathlib/exercises/mx-a-sequence-that-never-decreases/MonotoneFromSteps.lean`

Done when: `./prove check 30-mx` prints "goal met: pass".
