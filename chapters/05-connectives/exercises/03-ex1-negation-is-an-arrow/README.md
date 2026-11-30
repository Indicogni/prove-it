---
id: 05-03-ex1
tier: warm-up
minutes: 5
lesson: 05-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Negation is an arrow

`¬p` means `p → False`. The first theorem in the file, `not_not_intro`, is worked for you: `intro hnp` assumes `¬p`, and `exact hnp hp` feeds it the proof of `p`. Read it, then fill the two GAPs; each one is the last line of a proof of the same shape.

1. `not_of_to_false`: `intro hp` is supplied, so the goal is `False`. The hypothesis `h` says that from a proof of `p` you get a proof of `False`.
2. `anything_of_clash`: the goal `q` is any proposition at all, and nothing in the context mentions it. But `hp` and `hnp` contradict each other. `exfalso` is supplied and turned the goal into `False`; finish as the worked proof does.

`trivial` is turned off for this item, because it hides which move closes the goal. `contradiction` and `hnp hp` both work; write `exact hnp hp` at least once to see the clash.

The file is `chapters/05-connectives/exercises/03-ex1-negation-is-an-arrow/NotBasics.lean`.

Done when: `./prove check 05-03-ex1` prints "goal met: pass".
