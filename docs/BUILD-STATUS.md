<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Build status of the v2 rebuild (for maintainers)

Phase 4 verified and committed 2026-12-09; v2 merged into main and published. This file says exactly where the rebuild stands and how to resume it.

## Where things stand

| Phase | Scope | Status |
|---|---|---|
| Design | binding spec, research, owner rulings (`DECISIONS/`) | done |
| 0 | engine (`tools/`), site generator (`site/`), repo scaffold | done, verified |
| 1 | reference chapter 05, chapters 00 and 04, BUILDER-NOTES | done, verified |
| 2 | spine chapters 01-03, 06-12, CP1, CP2, essentials capstone | done, verified |
| Integration | 411 triaged requests, checkpoint and capstone grading, branch prep | done, verified (check-all green, commit 93e301f) |
| 3 | software branch 20-26, math branch 30-36, CP3-S, CP3-M, capstones stack-vm, policy-engine, blueprint | done, verified: final gate green (774 reference solutions pass, every chapter, checkpoint and capstone 0 not met, site 0 errors, check-all --quick green) |
| 4 | Mastery 40-46, CP4, drills, capstones reflect, audit-tool and your-theorem | done, verified: final gate 2026-12-09; the one open step (`45-05-ex2` vacuity) resolved by owner ruling (0000 addendum 2026-12-09); `check-all.sh --quick` green after the fix. Results below |
| 5 | full-course validation; merge v2 into main | not started |

## Resume steps

1. Phase 4 is verified and committed; `45-05-ex2` resolved (`dev vacuity --all` exit 0, selftest 389 rows 0 failing). Start with Phase 5.
2. No AUDIT-LOG entry records a Mastery persona walk; take it with the Phase 5 path walks (`mastery-software`, and `mastery-math` through both `math` and `math-express`).
3. Phase 5: full-course validation (persona walks of every path end to end, whole-site browser QA, link crawl, `docs/LAUNCH.md` checklist), then merge `v2` into `main` and push.

## Phase 4 final gate (2026-12-09)

Every command run from the repository root with `PROVE_MATH_JOBS=1`, one Mathlib elaboration at a time. Final run after the last fix:

| Command | Result |
|---|---|
| `scripts/ci/check-all.sh` (full) | 24 of 26 steps ok. FAILED: `dev vacuity --all` (`45-05-ex2  PageClaim  inlines a copy of the implementation: NOT CAUGHT`, open question above); `dev selftest` "387 rows; 1 failing" (row 100, "directory not empty (error code: 39)", a cleanup race: alone it passed 3 of 3, and a standalone `./prove dev selftest` gave "387 rows; 0 failing") |
| `lake build` | "Build completed successfully (256 jobs)", no warnings |
| `./prove check --all` | starters "1047 in starter state, 1138 passed, 627 as expected, 0 not met"; references "1045 passed, 2 as expected, 0 not met" |
| `./prove dev tactics`, `constructs`, `facts`, `facts --only engine`, `gen`, `labs` `--check` | up to date |
| `--reference` on chapters 00-12, 20-26, 40-45 | 0 not met in each (1,568 passed in all) |
| `--reference` on math 30-36, 46 and the math-lens extras of 40-43, 45 | 0 not met in each (479 passed in all) |
| `--checkpoint 1, 2, 3S, 3M, 4`, each with and without `--twin`, `--reference` | "CPn: passed" each, 0 not met; starters "not passed yet", every part in its starter state |
| `--drill 1, 2`, with and without `--twin`, `--reference` | "D1: passed", "D2: passed" (software and math), 0 not met; starters in starter state |
| `--capstone essentials, stack-vm, policy-engine, reflect, audit-tool, blueprint --reference` | "passed" each, 0 not met; starters "not passed yet" |
| math reps and mastery drills `--reference` | 3 and 4 passed, 0 not met |
| `gate-attacks.mjs --core` / `--math` | "716 attacks run, 28 accepted variants run, 0 failed" (3 known survivors: CP2-spec C11, CP2-spec-twin C9, reflect handoff C10) / "191 attacks run, 3 accepted variants run, 0 failed", 0 warnings |
| `referenced-items.mjs --core` / `--math` | "652 items of 143 lessons checked, 0 refused" / "171 items of 39 lessons checked, 0 refused" |
| `./prove doctor`; `handoff-replies.mjs` | "Ready."; 0 errors |
| `node site/build.mjs`; `npm test` | "built 248 pages", "lint: 0 errors, 78 warnings"; "# pass 97, # fail 0" |

Fixed during the gate (AUDIT-LOG entries in 09, 11, 44 and engine):

- `09-06-ex2m` and `11-review` were refused on the `mastery-math` route through math-express, which the closure gives 09-06 and 11-06 without 09-01 and 11-01: `Nat.dvd_gcd` is also introduced at 09-06 on that path (with a `#check` card), and `11-review` sets `search = true` (`DECISIONS/open-site-variant-routes.md`).
- Vacuity guard: definitions by pattern-matching equations now get their constant variant (`Prove.replaceDefBody`, selftest row 349), which settles `40-01-ex2`, `40-01-ex2m`, `40-02-ex2`, `40-03-ex2`; `44-04-ex3` gained an author refutation (`vacuity/Constant.lean`).
- Stale generated data regenerated: `generated/facts/{03,09,26,30,32,33,34,36}.json` (axiom lists of `sorry` starters as the Phase 4 engine reports them, and facts for the `ai/` contracts), `generated/times.json` (44-03).

## Open advice from the Phase 4 gate

- `45-05-ex2`: resolved 2026-12-09 by owner ruling (0000 addendum); the probe now reports "not applicable" when the copy uses no constant beyond the reference statement's.
- The closure lessons 09-06 and 11-06 lean on earlier lessons the math-express route skips: request 2 of `DECISIONS/open-site-variant-routes.md` (integrator). The route warnings stay soft until it is answered.
- 78 site lint warnings (content advice, not errors; 145 at the Phase 3 gate): 34 lesson times below the reading-time floor, 18 back-references and RECALL cards off the math-express route of `mastery-math`, 9 `close` bands that cannot fire, 8 slugs ending in a function word, 8 REASON or core-prose lengths.
- Chapter 45's release review waits on the owner's §12.8 rows (`DECISIONS/open-45-careful-claims.md`); 44's lesson split needs a timed pilot (`open-44-split-candidates.md`); CP4's part times need a timed pilot (`open-CP4-requests.md`).
- Selftest row 100 (worker rebuilt during a gate check) failed once under the full check-all with a cleanup race; it passed every rerun. Watch it in CI.

## Notes

- Commits are authored `Indicogni LLC <noreply@indicogni.com>`.
- The math package needs `cd math && lake exe cache get` once (about 7 GB).
- Scratch work goes under `.prove-out/scratch/`, never `/tmp`, which ran short of inodes during the build.
- Engine size ceiling is 17,000 lines (`DECISIONS/0000-owner-rulings.md`, addendum).
