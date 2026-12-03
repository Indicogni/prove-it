<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Build status of the v2 rebuild (for maintainers)

Paused 2026-12-03 for the weekly usage limit, after Phase 3 was verified. This file says exactly where the rebuild stands and how to resume it.

## Where things stand

| Phase | Scope | Status |
|---|---|---|
| Design | binding spec, research, owner rulings (`DECISIONS/`) | done |
| 0 | engine (`tools/`), site generator (`site/`), repo scaffold | done, verified |
| 1 | reference chapter 05, chapters 00 and 04, BUILDER-NOTES | done, verified |
| 2 | spine chapters 01-03, 06-12, CP1, CP2, essentials capstone | done, verified |
| Integration | 411 triaged requests, checkpoint and capstone grading, branch prep | done, verified (check-all green, commit 93e301f) |
| 3 | software branch 20-26, math branch 30-36, CP3-S, CP3-M, capstones stack-vm, policy-engine, blueprint | done, verified: final gate green (774 reference solutions pass, every chapter, checkpoint and capstone 0 not met, site 0 errors, check-all --quick green) |
| 4 | Mastery 40-46, CP4, drills, capstones reflect and audit-tool | not started |
| 5 | full-course validation; merge v2 into main | not started |

## Resume steps

1. Phase 3 is verified; start with Phase 4.
2. Phase 4 (Mastery): engine features from the AUTHORING §16.1 table (`libs`, `meta = "same-file"`, `meta = "module"`) were built in branch prep; check `DECISIONS/open-*` for anything filed since. Build chapters 40-45 (core) and 46 (math package) with the same chapter workflow (lead, lesson builders, gate, docs, integrator, seven-reviewer panel, arbiter, two fix rounds), then CP4, drills D1/D2, capstones `reflect` and `audit-tool`, then a Mastery persona walk and a final gate.
3. Phase 5: full-course validation (persona walks of every path end to end, whole-site browser QA, link crawl, `docs/LAUNCH.md` checklist), then merge `v2` into `main` and push.

## Open advice from the Phase 3 gate

- 145 site lint warnings remain (content advice, not errors): long proof states in 22-04 and 26-02, 26-01 timed below its reading floor, `Setoid` used in 32-05 before 41-00 introduces it, and answer positions skewed toward B in 12 chapter READMEs.
- Blueprint cheat C1 still passes `gate-attacks.mjs --math`, as its WHAT.md records.

## Notes

- Commits are authored `Indicogni LLC <noreply@indicogni.com>`.
- The math package needs `cd math && lake exe cache get` once (about 7 GB).
- Scratch work goes under `.prove-out/scratch/`, never `/tmp`, which ran short of inodes during the build.
- Engine size ceiling is 17,000 lines (`DECISIONS/0000-owner-rulings.md`, addendum).
