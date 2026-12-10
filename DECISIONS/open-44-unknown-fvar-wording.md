<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-44 Hidden check failing on an unknown free variable: misleading advice (engine)

Status: resolved 2026-12-09 (engine owner; see the last section). Before: open, not blocking. Filed 2026-12-08 by the chapter 44 fixer, round 1 (lean-truth finding).

## Evidence

Learner walk of `44-04-ex2m` on a scratch copy (`.prove-out/scratch/fix44/course`, rows simulated as in `open-44-requests.md` §11, deleted after the round): the reference `mul_ac` with `withMainContext` removed from its first line. `./prove --root <copy> check 44-04-ex2m` printed:

```text
goal not met: expected pass, got 1 failed check
  hidden-checks: a hidden check failed (`MulAc.Hidden.after_intro`): unknown free variable `_fvar.19505`. The hidden checks use your theorems exactly as the file states them; keep each statement and its binders as given (MulAc.Hidden.after_intro)
```

The learner changed no statement and no binder. The cause is that the tactic read the goal outside the main goal's local context, so the term it built mentions a variable of a context it never entered (lesson 44-03, `demos/ForgotContext.lean`). The same happens in `44-04-ex2`, Gate 44 and its twin, whose hidden suites each have an `after_intro` check.

## What the chapter does now

The hints of `44-04-ex2`, `44-04-ex2m`, `44-gate` and `44-gate-twin` say: "an unknown free variable in a hidden check means the tactic read the goal outside `withMainContext`".

## Request (engine owner)

When a hidden check fails with "unknown free variable" in a `meta` item, replace the advice about statements and binders with: "your elaborator built a term that mentions a variable from another local context; read the goal inside `withMainContext` (or the new goal's `withContext`)".

## Engine owner resolution (Mastery fixes, 2026-12-09)

Done. A hidden check whose message holds "unknown free variable" ends "Your elaborator built a term that mentions a variable from another local context; read the goal inside `withMainContext` (or the new goal's `withContext`)" instead of the advice about statements and binders (`Grade.checkHidden`). The hints may keep their sentence.
