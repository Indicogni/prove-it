---
id: 05-04-ex3
tier: stretch
minutes: 15
lesson: 05-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# "And" distributes over "or"

Prove `p ∧ (q ∨ r) ↔ (p ∧ q) ∨ (p ∧ r)`. This item is off the clock. The file supplies the skeleton: `constructor`, the two `case` blocks, and in each case the lines that take the hypothesis apart (`obtain` and `rcases`). Four GAPs are left, one per case, and in each one you build the goal from the parts in the context.

Before you start, read the statement in share-policy words, with `p` as "signed in", `q` as "owner" and `r` as "editor": a signed-in user who is an owner or an editor is a signed-in owner or a signed-in editor, and the other way round. Write that sentence in `chapters/05-connectives/NOTES.md` under 05-04, in your own words.

Then read the state at each GAP before you write: which parts are in the context, and which side of the goal can they build? Every connective from 05-01 and 05-02 appears.

When it passes, run `./prove axioms chapters/05-connectives/exercises/04-ex3-distribute-and-over-or/AndOrDistrib.lean` and confirm that your proof uses no axioms. If it lists one, find the step that brought it in.

File: `chapters/05-connectives/exercises/04-ex3-distribute-and-over-or/AndOrDistrib.lean`. Edit only the GAP regions.

Done when: `./prove check 05-04-ex3` prints "goal met: pass".
