<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02-03 Hidden checks run after a termination failure and time out

Status: resolved by the engine (verified 2026-12-01, chapter 02 fixer round 1), not blocking. Owner: engine. Recorded 2026-12-01 by the 02-03 lesson builder.

## Evidence

Learner walk on a scratch copy (`.prove-out/scratch/02-03-builder/course`, registry patched per `open-02-registry.md`), item `02-03-ex2`, with a plausible wrong answer whose last row calls the function on the whole list again:

```lean
  | x :: rest => countActive (x :: rest)
```

`./prove --root <scratch> check 02-03-ex2` prints:

```text
not elaborated: stopped after 60 s
goal not met: expected pass, got timeout; the file was not checked to its end
  builds: checking stopped after 60 s, the item's time limit; a loop or a slow `#eval` or `decide` in your file is the usual cause
```

The same learner file alone elaborates in well under a second with the `termination-failed` error (`fail to show termination for … failed to eliminate recursive application`). The time goes to the hidden fragment: Lean keeps the refused definition, and a hidden `#guard countActive [Phase.expired] == 0` appended to it runs the compiled, non-terminating code. Reproduced with a probe file (definition plus one `#guard`), stopped by `timeout 30`.

So the learner sees "a loop or a slow `#eval`" and no word about the real error, which is the one lesson 02-03 teaches (`demos/NotSmaller.lean`). For the "Redundant alternative" error the engine already says "the hidden checks … are judged once the problems above are fixed".

## What the lesson does now

`02-03-ex2 hint 2` says: if the check stops at its time limit instead of reporting a result, look at the recursive calls; each must get `rest`, never the whole list. The lesson's NotSmaller fold shows the real message.

## Request

Elaborate the learner file on its own first; when it has an error, report that error and skip the hidden fragment (as for other errors), instead of appending the fragment and running it.

## Resolution (verified by the chapter 02 fixer, round 1, 2026-12-01)

`countActive (x :: rest)` in `02-03-ex2` now gives "elaborated: 1 error (line 19: fail to show termination for)", Lean's message with "failed to eliminate recursive application", and "got an error in your file (termination failed, see above)"; the hidden checks are skipped until it is fixed. No time-out. Chapter applied: hint 2 of `02-03-ex2` now names "fail to show termination" and "failed to eliminate recursive application".
