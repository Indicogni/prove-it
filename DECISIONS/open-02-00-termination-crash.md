<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-02 A recursive call on the whole input crashes the grader (02-00-ex2)

Status: resolved by the engine (verified 2026-12-01, chapter 02 fixer round 1). Not blocking. Recorded 2026-12-01 by lesson builder 02-00. Same cause as `DECISIONS/open-00-self-ref-def-crash.md`, reached from a recursive function instead of a self-referential value.

## Evidence

On a scratch copy (`.prove-out/scratch/02-00-builder/course`, the rsync of BUILDER-NOTES, construct registry patched per `open-02-registry.md`), the 02-00-ex2 solution with one change in GAP g1, `MyNat.succ (MyNat.add m k)` replaced by `MyNat.succ (MyNat.add m n)` (the recursive call receives `n` itself, a mistake a learner new to recursion makes):

```text
$ ./prove --root .prove-out/scratch/02-00-builder/course check 02-00-ex2
02-00-ex2  PeanoArith.lean
not elaborated: Lean stopped early
goal not met: expected pass, got 1 failed check; the file was not checked to its end
  builds: Lean crashed while checking your file: a stack overflow, from deep recursion or a very large `#eval` result
```

Lean itself rejects the definition with a termination error ("fail to show termination for", the message of `chapters/02-data-you-define/demos/NotSmaller.lean`, which lesson 02-00 shows with `:::expected`). The grader never prints it: the hidden `#guard (MyNat.add two three).toNat == 5` runs the rejected function in the interpreter, which recurses until the stack overflows.

## What the chapter does now

Hint 1 of `02-00-ex2` says: "If the check says that Lean crashed with a stack overflow, look for a recursive call that receives `n` itself instead of its piece `k`: Lean refuses that definition, and the hidden checks still try to run it." The lesson's fold on `badLength` shows the termination message the learner would otherwise see in the editor. `check.toml` of `02-00-ex2` records the walk.

## Request

As in `open-00-self-ref-def-crash.md`: when the learner file has an elaboration error, report that error with its line (here `termination-failed`) and skip the hidden fragment, instead of evaluating a declaration Lean already rejected. Once that lands, delete the crash sentence from hint 1.

## Resolution (verified by the chapter 02 fixer, round 1, 2026-12-01)

On the real tree, a `MyNat.add` whose recursive call receives `n` itself now gives "elaborated: 1 error (line 32: fail to show termination for)", the full Lean message ("failed to infer structural recursion … no parameters suitable for structural recursion"), and "goal not met: expected pass, got an error in your file (termination failed, see above)" with "hidden-checks: the hidden checks use your theorems and definitions, so they are judged once the problems above are fixed". No crash. Chapter applied: `02-00-ex2` hint 1 now quotes "fail to show termination" instead of the crash sentence, and the item's `check.toml` comment records the new behaviour (the item itself changed in the same round: `add` is supplied, the learner writes `pred` and `mul`).
