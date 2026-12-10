<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-45-05-ex2 The "inlines a copy" probe on a page model that is one call

Status: resolved 2026-12-09 (owner ruling: option 1; see Resolution). Recorded 2026-12-09 at the Phase 4 final gate; it had blocked the full `scripts/ci/check-all.sh` (its `./prove dev vacuity --all` step exited 1), not any learner verdict.

## Evidence

`./prove dev vacuity --all`:

```text
45-05-ex2  PageClaim  inlines a copy of the implementation: NOT CAUGHT (check 11 must fail)
```

`45-05-ex2` asks the learner to state `PageClaim page`, the claim the leaderboard page relies on, decided by mutation against `impl = "pageShows"`. The supplied model is `def pageShows (xs : List Nat) : Nat := best xs`, and the reference statement is `∀ xs : List Nat, page xs = best xs`. The probe's copy (`def vacuityCopy (xs) : Nat := best xs`, statement `page = vacuityCopy`) uses only `best`, which `vocabulary` must name because the reference statement names it. No vocabulary that admits the reference statement can refuse the copy: the implementation's body is the statement's right-hand side.

## Why it is not fixed here

Owner ruling 0006 #14 exempts only implementations built from the logical core of check 11 ("not applicable", and the README says that a statement which recomputes the function passes and inherits its bugs). This case is the same in kind, but widening the exemption is the owner's call.

## Options

1. Owner: extend ruling 14 to "the copy uses no constant beyond those the reference statement uses", and the engine owner reports that case as not applicable (`Prove.Dev.Vacuity`, the `coreOnly` branch, about 15 lines, one selftest row). The item README then says that `page xs = best xs` is the claim, and that a statement which recomputes `best` inherits its bugs.
2. Chapter 45 owner: give the page model a body that is not the claim's right-hand side (for example a page that formats or caps the number, with `PageClaim` stating the part the page relies on), so that check 11 can refuse a copy.

## Resolution

Owner ruling, 2026-12-09: option 1, recorded as the 2026-12-09 addendum to `0000-owner-rulings.md` (extending 0006 #14). The engine owner implemented it in `Prove.Dev.Vacuity` (the inlined-copy branch): when check 11 does not refuse the copy, the copy and the reference statement are each graded with an empty vocabulary, and when every constant refused for the copy is also refused for the reference statement, the probe is reported as "not applicable (the implementation uses no constant beyond those the reference statement uses (…), …)", a reason distinct from the logical-core case. Selftest rows 350 (not applicable, `Nat.min` in both) and 351 (a vocabulary broader than the reference statement still gives NOT CAUGHT). The `45-05-ex2` README now says that the claim is `page xs = best xs` for every board and that a statement which recomputes `best` passes and inherits its bugs. `./prove dev vacuity 45-05-ex2` reports the probe as not applicable (`ReleaseCoverage.best`).
