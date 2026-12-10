<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-44-05 Hidden check refused by the kernel: misleading wording (engine)

Status: resolved 2026-12-09 (engine owner) (see the last section). Before: not blocking. Recorded 2026-12-08 by the 44-05 lesson builder.

## Evidence

Learner walk of `44-05-ex1` on a scratch copy (`.prove-out/scratch/44-05/course`, deleted after the run): the simproc body was replaced by a plausible wrong answer that drops the shape check,

```lean
  return Simp.Step.done { expr := mkNatLit (3 * e.appArg!.nat?.getD 0) }
```

so that `triple n` for a variable becomes `0`. The hidden theorem `TripleSimproc.Hidden.triple_var` (`triple n = triple n + 0 := by simp only [reduceTriple, Nat.add_zero]`) is then refused by the kernel, as the lesson teaches. `./prove --root <copy> check 44-05-ex1` printed:

```text
goal not met: expected pass, got 2 failed checks
  hidden-checks: `TripleSimproc.Hidden.triple_var` is under `Hidden`; names under `Hidden` are reserved for the course's hidden checks, so rename your declaration or namespace (TripleSimproc.Hidden.triple_var)
  hidden-checks: a hidden check failed: (kernel) declaration type mismatch, 'TripleSimproc.Hidden.triple_var' has type ∀ (n : Nat), 0 = 0 but it is expected to have type ∀ (n : Nat), triple n = triple n + 0. The hidden checks use your theorems exactly as the file states them; keep each statement and its binders as given
```

The second finding is right and useful. The first is wrong: the learner declared nothing under `Hidden`; the kernel refused the course's own hidden theorem, so Lean added it as an axiom, and the reserved-name check seems to read that axiom as a learner declaration. The advice appended to the second finding ("keep each statement and its binders as given") also does not fit: the learner changed no statement; their simproc made a false step.

## What the chapter does now

Nothing changes in the item. HINTS 44-05-ex1 hint 3 says what a kernel error on the hidden check of `triple n` means.

## Request (engine owner)

1. Do not report a reserved-name finding for a declaration of the appended hidden fragment, also when the kernel refused it and Lean kept it as an axiom.
2. When a hidden check fails with a kernel message (`(kernel) …`), drop the advice about keeping statements and binders, or replace it with: "the kernel refused the proof this hidden check built with your code; a step your code produced does not hold".

## Engine owner resolution (Mastery fixes, 2026-12-09)

Both requests applied (selftest rows 306, 307, 308).

1. The worker gives a constant that Lean's error recovery added (kernel axiom, elaborator theorem: `Common.recoveredAxiom`) the range of the kernel error that names it, so a hidden theorem the kernel refused stays in the appended part and gets no reserved-name finding. Row 307 fails without the fix ("names under `Hidden` are reserved") and passes with it.
2. A hidden check whose message starts `(kernel)` ends "The kernel refused the proof this hidden check built with your code; a step your code produced does not hold" instead of the advice about statements and binders.

The same round fixes the arbiter's finding on `./prove axioms` (`.prove-out/scratch/arbiter/lean/KR3.lean`): `Common.axiomsOf` reads each constant from the kernel's environment first, so `./prove axioms` lists `bad` for `uses_bad`, as `#print axioms` does, and names `bad` as "the kernel refused this declaration on line N" (row 308 pins `#print axioms` in the fixture with `#guard_msgs`).
