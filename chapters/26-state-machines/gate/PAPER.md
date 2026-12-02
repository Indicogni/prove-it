<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 26 paper item: why the invariant is kept

This part is graded by you, against "26-gate paper rubric" in
`chapters/26-state-machines/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric. Write in sentences, as you would explain the protocol to a teammate who has not
seen Lean.

## 1. Two steps, in prose

Write the invariant you proved in `ConfigCommit.lean` as one or two sentences about replicas and
the coordinator, with no Lean in them. Then prove in prose that each of these two steps keeps it,
from any state that satisfies it:

1. `decideCommit`: the coordinator decides commit.
2. `applyAbort`: a prepared replica drops the change after the coordinator decided abort.

For each step, say which part of your invariant must be shown again after the step, which guard
of the rule you use, and which part of the invariant before the step you use.

## 2. Why `Agreement` alone is not enough

Describe one state, in words and in counts, in which `Agreement` holds and one step leads to a
state where it fails. Name the step. Then answer: can a run reach your state? Say why not, in one
or two sentences, and say what the name for such a state is.

## 3. What the counting model leaves out

The model counts replicas and never names one. Name one property of the real rollout that this
model cannot state, and one failure of a real network that the model does not include. One
sentence each.
