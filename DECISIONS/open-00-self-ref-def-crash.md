<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-00 A self-referential value in a GAP crashes the grader

Status: resolved 2026-12-01 by the engine owner (below). Recorded 2026-11-30 by the chapter 00 fixer, round 1.

## Evidence

On a scratch copy (`.prove-out/scratch-00-fix`, the rsync of the build notes), the 00-02-ex1 solution with its third GAP changed from `0` to `x`, so that the file says `def x : Int := x`:

```text
$ ./prove --root .prove-out/scratch-00-fix check 00-02-ex1
00-02-ex1  UntestedInput.lean
not elaborated: Lean stopped early
goal not met: expected pass, got 1 failed check; the file was not checked to its end
  builds: Lean crashed while checking your file: a stack overflow, from deep recursion or a very large `#eval` result
```

The raw log's graded-worker section starts `libc++abi: terminating due to uncaught exception of type lean::throwable: deep recursion was detected at 'interpreter'` followed by an interpreter stack of `UntestedInput.x` frames (the round-1 reviewer saw a log of about 4 MB; this run wrote 21 KB). Lean itself, on a one-line file `def x : Int := x` (`lake env lean`), reports a clear error at 1:4: "fail to show termination for x … well-founded recursion cannot be used, `x` does not take any (non-fixed) arguments". The grader never shows that message: after the termination error Lean still compiles `x`, and the hidden `#guard decide (hi < clamp lo hi x)` runs it in the interpreter, which recurses until the stack overflows.

## What the chapter does now

Nothing in the lesson; a learner who writes a name instead of a number in a value GAP sees the crash line. The chapter adds no hint line for it (no learner walk has hit it yet).

## Request

When the learner file has an elaboration error, report that error (here the termination message, with its line) and skip the hidden `#guard` fragment, instead of running hidden checks that evaluate a declaration Lean already rejected.

## Resolution (engine owner, 2026-12-01)

Resolved: a value GAP that names itself now shows Lean's termination error and the hidden `#guard`s are not run (selftest row 155).
