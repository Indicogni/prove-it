<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 26 twin paper item: why the invariant is kept

This part is graded by you, against "26-gate-twin paper rubric" in
`chapters/26-state-machines/HINTS.md`. Write your answers in your own `NOTES.md` or on paper, then
open the rubric. Write in sentences, as you would explain the ring to a teammate who has not seen
Lean.

## 1. Two steps, in prose

Write the invariant you proved in `TokenRing.lean` as one sentence about writers and copies of the
token, with no Lean in it. Then prove in prose that each of these two steps keeps it, from any
state that satisfies it:

1. `receive`: an idle writer takes a token off the wire.
2. `regenerate`: the monitor, in recovery, makes a new token for an idle writer.

For each step, say how the number of copies changes, and which guard of the rule, or which part of
the invariant before the step, you use. One of the two steps needs what the invariant says about
recovery; say which, and why.

## 2. Why `MutualExclusion` alone is not enough

Describe one state, in words and in counts, in which `MutualExclusion` holds and one step leads to a
state where it fails. Name the step. Then answer: can a run reach your state? Say why not, in one
or two sentences, and say what the name for such a state is.

## 3. Why "exactly one copy" fails

A teammate proposes "the copies of the token number exactly one". Name the step that breaks it, and
say in one sentence why the protocol is still safe after that step. Then a second teammate proposes
"at most one copy of the token", with nothing about the monitor's mode: name the step that breaks
that, and the state it breaks from.
