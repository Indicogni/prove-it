---
id: 05-05-ex1
tier: warm-up
minutes: 5
lesson: 05-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Proofs from nothing

The starter proves `false_implies` for you: from a proof of `False`, any proposition follows. Two more theorems have hypotheses that can never all hold. Prove them.

- `from_clash`: `hp` says `p` holds and `hnp` says it does not. The goal `q ∧ ¬q` can never be true, yet it is provable here. The first line, `exfalso`, is supplied; finish the proof.
- `from_false_pair`: `h` is a pair whose second half is a proof of `False`.

`trivial` is turned off for this item, because it hides which move closes the goal. `contradiction` and `hnp hp` both work; write `exact hnp hp` at least once to see the clash.

Neither theorem tells you anything about `q`. Keep that in mind; the lesson is about exactly this.

File: `chapters/05-connectives/exercises/05-ex1-proofs-from-nothing/FromNothing.lean`

Done when: `./prove check 05-05-ex1` prints "goal met: pass".
