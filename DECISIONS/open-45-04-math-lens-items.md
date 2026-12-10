<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-45-04 Math-lens items of chapter 45 cannot be checked by ID

Status: resolved 2026-12-09 (engine owner) (see the last section). Before: Not blocking for 45-04: the Core's math variant ships in the core folder (below). Blocking for any chapter 40–45 math-lens item that needs Mathlib. Recorded 2026-12-08 by the 45-04 lesson builder.

## Evidence

The 45-04 brief put `45-04-ex2m` (a Mathlib skeleton) under `math/chapters/45-proofs-in-an-ai-world/exercises/04-ex2m-skeleton-in-mathlib/`, with its solution under `math/solutions/chapters/45-proofs-in-an-ai-world/…`. With both folders in place:

```text
$ ./prove check 45-04-ex2m
usage: no item, file or folder `45-04-ex2m`; did you mean 45-02-ex2m? (`./prove next` names the next item on your path)
$ ./prove check math/chapters/45-proofs-in-an-ai-world/exercises/04-ex2m-skeleton-in-mathlib
nothing to check
$ ./prove check math/chapters/45-proofs-in-an-ai-world/exercises/04-ex2m-skeleton-in-mathlib/SqrtTwoSkeleton.lean
usage: no item, file or folder `45-04-ex2m`; did you mean 45-02-ex2m? …
```

`Common.Paths.findChapterDir` returns one folder per chapter number, the default package's first (`chapters/45-…` for chapter 45), and `resolveItem` then looks for the item only there. `./prove check 45-04` and `./prove check chapters/45-…` use the same lookup, so a math-lens item of a core Mastery chapter is never graded, and `check --all` cannot reach it either. The chapter's math demo (`math/chapters/45-…/demos/FermatStatement.lean`) is unaffected: demos are checked by folder.

## What the chapter does now

`45-04-ex2m` is a core item, `chapters/45-proofs-in-an-ai-world/exercises/04-ex2m-a-skeleton-for-root-two/`: the same skill (a skeleton whose main theorem is proved from three leaves; the leaves are the GAPs; `names_used` on the inner edge), on the classical proof that the square root of 2 is not a fraction, stated over `Nat` with a course-defined `Coprime`. It needs no Mathlib name, so it passes check 12 on every Mastery path (`./prove check 45-04-ex2m --reference` → "goal met: pass … tactics within the 45-04 policy"). The spike of the Mathlib version (`Mathlib.Tactic.Ring`, `Mathlib.Tactic.NormNum`, `Nat.pow_mod`, `Nat.mod_eq_zero_of_dvd`, `Nat.dvd_of_mod_eq_zero`, `Nat.dvd_gcd`, `ring_nf`, `norm_num`) elaborated on the pin; it was removed rather than shipped ungradable. The lesson's two-handed math block is named "the square root of 2" instead of "a skeleton in Mathlib".

## Request

Let `resolveItem` (and the lesson and chapter targets of `./prove check`) look in both packages' chapter folders for a Mastery chapter (40–45), choosing the one that holds the item folder with a solution mirror, so that `./prove check 45-04-ex2m` finds `math/chapters/45-…/exercises/04-ex2m-…`. Restore table for 45-04, if the integrator wants the Mathlib variant once this lands: move the item to `math/chapters/45-proofs-in-an-ai-world/exercises/04-ex2m-…` with a Mathlib statement (the spike above), its solution to `math/solutions/…`, and rename the two-handed block.

Related: `DECISIONS/open-45-integrator-requests.md` §4 (layout of math-lens extras).

## Engine owner resolution (Mastery fixes, 2026-12-09)

Resolved by `open-45-05-math-item-lookup.md` (both packages' chapter folders are searched; a math-package item of a Mastery lesson is judged on `mastery-math`). The restore table (moving `45-04-ex2m` back to a Mathlib item) is the chapter's choice; the core item that ships now passes and needs nothing.
