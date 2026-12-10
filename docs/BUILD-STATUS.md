<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Build status of the v2 rebuild (for maintainers)

Phase 5 final gate green 2026-12-10, on the working tree over commit 627a1576 with the Phase 5 first-pass fixes applied (not yet committed). Version 2 is merged into `main` and published at indicogni.com/learn/prove-it/. What remains is owner work: the release go/no-go, the release tag and the items listed under "Open items for the owner" below. This file says exactly where things stand and how to resume.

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
| 5 | full-course validation of the published course | final gate green 2026-12-10: full `check-all.sh` (27 of 27 steps), the math package job, every reference, checkpoint, drill and capstone, the site build and both test runs (results below). The first pass (arbitration of the persona walks, site QA and link crawl, 2026-12-09) is applied by the docs, engine and site owners. Open: the owner items below, then the release go/no-go |

## Resume steps

1. Commit the Phase 5 working tree (the first-pass fixes the final gate below ran on).
2. The owner closes "Open items for the owner" below, starting with the release go/no-go and the release tag (`docs/LAUNCH.md` lists the same items with their evidence).
3. Run the pilot backlog below with the first human pilot; each item's DECISIONS file names the cut to make if the measured time is over.

## Phase 5 final gate (2026-12-10)

Every command run from the repository root with `PROVE_MATH_JOBS=1`, one Mathlib elaboration at a time, one after another, on the working tree over commit 627a1576. No step failed, so no fix was needed and this run is the final one. Logs: `.prove-out/scratch/phase5-gate/run1/` (one file per command, `SUMMARY.txt` lists exit codes and times).

| Command | Result |
|---|---|
| `scripts/ci/check-all.sh` (full, not `--quick`) | "check-all: every step passed", 27 of 27 steps ok, 0 failed (2 h 47 min) |
| within it: `lake build` | "Build completed successfully (256 jobs)", no warnings |
| within it: `./prove check --all` | starters "1047 in starter state, 1140 passed, 629 as expected, 0 not met"; references "0 in starter state, 1045 passed, 2 as expected, 0 not met" |
| within it: `./prove dev tactics`, `constructs`, `facts`, `facts --only engine`, `gen`, `labs` `--check`; `dev vacuity --all` | up to date; vacuity ok |
| within it: Truth Table, Quantifier Game and Evaluation Stepper cross-checks; evidence files; audit-tool oracle | ok; "34 pinned reports compared with ./prove axioms and ./prove ai-check" |
| within it: `gate-attacks.mjs --core` | "719 attacks run, 31 accepted variants run, 0 failed"; 4 known-survivor warnings (CP2-spec C11, CP2-spec-twin C9, policy-engine handoff C12, reflect handoff C10) |
| within it: `referenced-items.mjs --core` | "652 items of 143 lessons checked, 0 refused on policy or axioms" |
| within it: `./prove dev selftest` | "414 rows; 0 failing" (row 100 passed under the full run this time) |
| within it: site build, site tests, fixture build | "built 249 pages", "lint: 0 errors, 12 warnings", `generated/times.json` current; "# pass 117, # fail 0" (7 browser tests skipped); fixture "lint: 0 errors, 6 warnings" |
| math package job: `./prove doctor`; `evaluation-stepper-lean.mjs --run` | "Ready." (Mathlib found, sandbox available); ok |
| `--reference` on math 30-36 and 46 | 0 not met in each; passed 59, 51, 80, 61, 71, 47, 56 and 40 (465 in all) |
| `--reference` on the math-lens items of 40, 41, 42, 43, 45 | 0 not met in each (15 passed in all) |
| `--capstone blueprint --reference`; `math/drills/reps`, `math/drills/mastery --reference` | "capstone-blueprint: passed"; 3 and 4 passed, 0 not met |
| `gate-attacks.mjs --math` | "191 attacks run, 3 accepted variants run, 0 failed", "0 errors, 0 warnings" |
| `referenced-items.mjs --math` | "171 items of 39 lessons checked, 0 refused on policy or axioms", 0 warnings |
| `--reference` on chapters 00-12 | 0 not met in each (784 passed, 233 as expected) |
| `--reference` on chapters 20-26 | 0 not met in each (379 passed, 117 as expected) |
| `--reference` on chapters 40-45 | 0 not met in each (406 passed, 124 as expected) |
| `--checkpoint 1, 2, 3S, 3M, 4`, each with and without `--twin`, `--reference` | "CP1: passed", "CP2: passed", "CP3-S: passed", "CP3-M: passed", "CP4: passed" in all ten runs |
| the same ten without `--reference` (starters) | "not passed yet" each, every part in its starter state |
| `--drill 1, 2`, with and without `--twin`, `--reference` | "D1: passed", "D2: passed" (software, math) in all four runs; starters "not passed yet", both variants in their starter state |
| `--capstone essentials, stack-vm, policy-engine, reflect, audit-tool, blueprint --reference` | "passed" each; starters "not passed yet" |
| `--capstone your-theorem` (with and without `--reference`) | "self-checked: `./prove` grades no part of this capstone" (as designed) |
| `node site/build.mjs` | "built 249 pages … 34 chapters (34 built), 183 lessons", "lint: 0 errors, 12 warnings" |
| `npm test` | "# tests 124, # pass 117, # fail 0, # skipped 7" (the 7 need a browser) |
| `PROVE_IT_BROWSER=1 npm test` | "# tests 124, # pass 124, # fail 0, # skipped 0" |

In all: 1,569 core and 480 math-package reference solutions pass, 0 not met anywhere.

## Open advice from the Phase 5 gate

- 12 site lint warnings (78 at the Phase 4 gate), all content length or time advice, no errors: 7 REASON lengths over 1,600 words (12-06, 31-03, 41-02, 42-05, 45-01, 45-03, 45-05); 3 core-prose lengths over 2,800 words (36-05, 45-03, 45-05); 2 lessons stamped below their reading-time floor (26-01: 45 against 57; 44-04: 45 against 46). The lint refuses minutes above 45, so both wait on the owner's §3.4 cap ruling (26-01 below; 44-04 is the 44 split in the pilot backlog). 45-03 and 45-05 are pilot backlog items.
- Four known survivors remain, each recorded in its `WHAT.md` and reported as a warning by `gate-attacks.mjs --core`: CP2-spec C11, CP2-spec-twin C9 (`DECISIONS/open-CP2-requests.md`), reflect handoff C10 and policy-engine handoff C12 (`DECISIONS/open-capstone-reflect-requests.md` §7). Blueprint C1 is refused and its `WHAT.md` no longer calls it a survivor.
- Stale sentence, chapter 41 owner: `solutions/chapters/41-under-the-hood/exercises/02-ex2m-strong-induction/cheats/C1/WHAT.md` says C4 "passes (KNOWN SURVIVOR)", but C4 is now refused ("goal not met: expected pass, got 1 failed check", `names_used` after beta reduction) and its own `WHAT.md` says so. Reword C1's line; it does not start with "KNOWN SURVIVOR", so no check reads it.
- Selftest row 100 (cleanup race) passed under this full run; keep watching it in CI.

## Open items for the owner (deferred by the Phase 5 arbiter)

None of these is a defect an agent may fix: each needs the owner, a maintainer, the root-site owner or a human pilot. "Recommended" is the arbiter's advice.

| Item | Who | Why deferred; recommendation |
|---|---|---|
| Engine policy: grade an item against the learner's recorded path (or the union of routes) instead of "every path through its lesson" (walks: beginner-b 12-03-ex2 and gate 12; student gates 09 and 11, `rw … at`, `rwa`, `fun_induction`; mastery-software 45-02-ex2 `List.mem_cons`, 44-04-ex2 `for … in`; engineer, one library-fact policy for the software branch; engine choice of gate twin by lens) | owner | AUTHORING §8 check 12 and §3.7 bind the current rule. The local remedies (route messages, README lines, the `Nat.dvd_mul_left` row, the twin-first wording) are applied |
| `chapters/26-state-machines/lessons/01-transition-systems.md`: minutes 45, floor 57 (`DECISIONS/open-26-core-scope.md`, rounds 1-4) | owner | The lint refuses minutes above 45 (§3.4 cap) and the Core size is an owner question. Recommended: option (a1), split 26-01 into "Transition systems" and "Runs and invariants", with a cap exception for chapter 26 and redirects for moved URLs. Blocks the release of 26-01 since round 2 |
| Chapter 45 careful claims (`DECISIONS/open-45-careful-claims.md`, AUTHORING §12.8, `site/pages/claims.md` and its lint) | owner, then site owner | The §12.8 approved rows (Aristotle, AlphaProof, Equational Theories Project, FLT 2026, Cedar, no Tau Ceti row) are owner text; the shipped lessons already use corrected wording. After the owner amends the table, the site owner adds `claims.md` and its lint, and chapter 45 holds its release review |
| Spec deviations awaiting confirmation: `open-07-spine-fix-stretch`, `open-35-00-placement-commits`, `open-43/44-gate-fade-waiver`, `open-44-metaprogramming-book`, `open-41-ai1-revealed-by`, `open-site-mastery-review` §2.1-2.2, `open-capstone-your-theorem-requests` §3-4, `open-capstone-reflect-requests` §6 and §8, `open-CP4-requests` §6, §7 and §9, `open-engine-ai-check-hypotheses` §1, `open-site-mastery-preflight` §4.4, `open-CP2-requests` §4.5 | owner | Only the owner can ratify or reverse binding AUTHORING and CURRICULUM text. Recommended: one ruling file (the arbiter proposed `0009-owner-rulings-finish.md`; 0009 is now taken by `0009-integrator-rulings-phase5.md`, so the next free number, 0010) that ratifies each shipped behaviour, copies the §8.2 `ai-check` line from `./prove help`, and amends §5.3 item 2 to "CP2 on routes that include it" |
| GitHub repository settings: template off, private vulnerability reporting off, secret scanning and push protection off, no Dependabot, `main` unprotected, no rulesets or tag protection, CODEOWNERS team `Indicogni/maintainers` unknown (22 errors), required-check names that do not exist (verified with `gh api`) | repository owner | Account settings. The documentation side (a private-copy fallback until the template is on) is applied. Recommended: enable the template setting, private reporting, secret scanning with push protection and Dependabot; create the maintainers team; protect `main` requiring integrity, proofs and site; reconcile CONTRIBUTING's checklist with the workflows that exist |
| GitHub repository description, homepage and topics (the description is the v1 title with an em dash; homepage https://indicogni.com; no topics) | repository owner | Repository metadata. Recommended: the v2 title and tagline from `site.json`, homepage https://indicogni.com/learn/prove-it/, topics lean4, theorem-proving, mathlib, formal-verification |
| Root site course card at https://indicogni.com/ (live: "Formally Verified Software in Lean 4", "16 chapters") | root-site owner | Needs a deploy of `indicogni-site`, which builders may not do. Apply the `docs/LAUNCH.md` `projects.json` entry (34 chapters · 183 lessons · Lean 4 · Mathlib; the build above confirms 34 and 183) |
| `.github/workflows/integrity.yml` gitleaks failure ("leaks found: 9", all generic-api-key false positives) | maintainer | A `.gitleaks.toml` allowlist turns a red check green, and AGENTS.md forbids an agent from weakening `.github/**` for that. A maintainer reviews the 9 fingerprints and allowlists them. Also confirm the `proofs` runs for 627a1576 (still pending after 51 minutes when checked) complete |
| Live HSTS `max-age=15552000` against `dist/_headers` and AUTHORING §10.8 (31536000) | owner | The Cloudflare zone setting overrides the asset header. Set the zone to 31536000, or record that the zone value governs |
| Publishing before Phase 5 (owner ruling "branch" in `DECISIONS/0000`: `main` replaced only when the whole course passes validation); release tag; release go/no-go record | owner | `main` already equals v2 and the site is live. The owner records a ruling that accepts publishing ahead of Phase 5 (or treats the site as a preview until now), then creates the release tag and the go/no-go record. The final gate above is the validation evidence |
| Lesson minutes at beginner reading speed (about 150 words a minute) or per-lens times (walks beginner-a, beginner-b, student) | owner and a human pilot | §3.2 fixes the formula at 200 words a minute and §3.4 lets measured pilot medians decide. The re-stamp to the current floor and a stated reading-speed note are applied |
| Pilot-timed items: the 44 split candidates, CP4 part times, 35-01/02/03/05 and 46-01 lengths, the 22 gate spike, 00-02 Proof Theater time, the 45-03 and 45-05 length warnings, Gate 34 ("75 minutes unrealistic", walk-mathematician) | human pilot | §3.4 lets measured medians decide; an AI walker's experience is not a timing. Listed in the pilot backlog below. For 45-05 the owner may move one case-study section into `CONCEPTS.md` or a deeper fold before the pilot |
| A "code fast lane" for the software path in `site/paths.json` (walk-engineer) | owner | A curriculum change (new condensed lessons or a placement mechanism in CURRICULUM.md and `paths.json`), not a defect fix |
| Deferred engine work: the open-* requests that open-advice lists (`dev facts --env`, calc theater steps, oracle driver, `csimp`, and others); CP2 `statement_numerals` key (§12); reflect C10 semantic `shows` (§7); chapter 42 library versions as importable modules for the Infoview (walk-mastery-software) | owner (scheduled) | Scheduled for the consolidation pass after Release 3. The engine measures 16,423 lines against the 17,000 ceiling, and each item ships a documented workaround. The untriaged-request lines and the CP4 line check are applied |
| Owner backlog: `open-math-branch-scope` (calculus-entry lesson), `open-site-math-express-budget` (about 38 h 40 min against a 34 h target), `open-engine-lens-primary`, `open-02-overlay-test-lines`, `open-site-mastery-review` §2.3 | owner | Preferences and backlog, no shipped defect; the budget waits on pilot medians. Their Status lines read as backlog |
| CI step that re-runs the your-theorem capstone's quoted outputs (`open-capstone-your-theorem-requests` §6); a weekly check that live.lean-lang.org's mathlib-stable still names v4.36.0 | maintainer | Both need new workflows (`.github/**`, maintainer-owned; `weekly.yml` does not exist). The your-theorem outputs were walked on 2026-12-09, and the version caveat sits beside the live links |

## Phase 4 final gate (2026-12-09, history)

Every command run from the repository root with `PROVE_MATH_JOBS=1`, one Mathlib elaboration at a time. Final run after the last fix:

| Command | Result |
|---|---|
| `scripts/ci/check-all.sh` (full) | 24 of 26 steps ok. FAILED: `dev vacuity --all` (`45-05-ex2  PageClaim  inlines a copy of the implementation: NOT CAUGHT`, since resolved by owner ruling); `dev selftest` "387 rows; 1 failing" (row 100, "directory not empty (error code: 39)", a cleanup race: alone it passed 3 of 3, and a standalone `./prove dev selftest` gave "387 rows; 0 failing") |
| `lake build` | "Build completed successfully (256 jobs)", no warnings |
| `./prove check --all` | starters "1047 in starter state, 1138 passed, 627 as expected, 0 not met"; references "1045 passed, 2 as expected, 0 not met" |
| `./prove dev tactics`, `constructs`, `facts`, `facts --only engine`, `gen`, `labs` `--check` | up to date |
| `--reference` on chapters 00-12, 20-26, 40-45 | 0 not met in each (1,568 passed in all) |
| `--reference` on math 30-36, 46 and the math-lens extras of 40-43, 45 | 0 not met in each (479 passed in all) |
| `--checkpoint 1, 2, 3S, 3M, 4`, each with and without `--twin`, `--reference` | "CPn: passed" each, 0 not met; starters "not passed yet", every part in its starter state |
| `--drill 1, 2`, with and without `--twin`, `--reference` | "D1: passed", "D2: passed" (software and math), 0 not met; starters in starter state |
| `--capstone essentials, stack-vm, policy-engine, reflect, audit-tool, blueprint --reference` | "passed" each, 0 not met; starters "not passed yet" |
| math reps and mastery drills `--reference` | 3 and 4 passed, 0 not met |
| `gate-attacks.mjs --core` / `--math` | "716 attacks run, 28 accepted variants run, 0 failed" (3 known survivors: CP2-spec C11, CP2-spec-twin C9, reflect handoff C10; a fourth, policy-engine handoff C12, recorded 2026-12-09) / "191 attacks run, 3 accepted variants run, 0 failed", 0 warnings |
| `referenced-items.mjs --core` / `--math` | "652 items of 143 lessons checked, 0 refused" / "171 items of 39 lessons checked, 0 refused" |
| `./prove doctor`; `handoff-replies.mjs` | "Ready."; 0 errors |
| `node site/build.mjs`; `npm test` | "built 248 pages", "lint: 0 errors, 78 warnings"; "# pass 97, # fail 0" |

Fixed during the gate (AUDIT-LOG entries in 09, 11, 44 and engine):

- `09-06-ex2m` and `11-review` were refused on the `mastery-math` route through math-express, which the closure gives 09-06 and 11-06 without 09-01 and 11-01: `Nat.dvd_gcd` is also introduced at 09-06 on that path (with a `#check` card), and `11-review` sets `search = true` (`DECISIONS/open-site-variant-routes.md`).
- Vacuity guard: definitions by pattern-matching equations now get their constant variant (`Prove.replaceDefBody`, selftest row 349), which settles `40-01-ex2`, `40-01-ex2m`, `40-02-ex2`, `40-03-ex2`; `44-04-ex3` gained an author refutation (`vacuity/Constant.lean`).
- Stale generated data regenerated: `generated/facts/{03,09,26,30,32,33,34,36}.json` (axiom lists of `sorry` starters as the Phase 4 engine reports them, and facts for the `ai/` contracts), `generated/times.json` (44-03).

## Pilot backlog (not release blockers)

Each item waits for a timed human pilot. When the measured median is over the limit, the cut its DECISIONS file names applies.

| Item | Measure | Cut if over | DECISIONS file |
|---|---|---|---|
| 00-02 time to the first proof state | 00-01 LAB and 00-02 Proof Theater, against a 15-minute median | show `FirstProof@s1` as a `:::state` in 00-01, or move 00-02's LAB earlier (owner ruling 0006 #1) | `open-00-pilot-time.md` |
| 22 gate spike | Gate 22, Gate 26 and their twins, against the raised minutes | split each gate (Gate 22's `IsMaxOf` tests and the init obligation as a Warm-up) | `open-22-time-and-long-goals.md` |
| 34 gate time | Gate 34 and its twin, against its stated minutes | none named yet; the chapter 34 owner names one with the data | `open-34-gate-requests.md` |
| 35-01, 35-02, 35-03, 35-05 lengths | median core time, against 45 minutes | 35-01 after "The proof, move by move"; 35-02 before "The squeeze"; 35-03 before "Bounded: the tail and the head"; 35-05 before "Monotone convergence, the second tool" | `open-35-lesson-length.md` |
| 44 split | 44-01, 44-03, 44-04 core time, against 45 minutes | 44-03 into "a tactic's life" and "search tactics"; 44-04 into "reflection by hand" and the reflective tactic; a sixth lesson needs the owner's exception to §4.1 | `open-44-split-candidates.md` |
| 45-03, 45-05 lengths | 45-03 core time, against 45 minutes | 45-03 first ("Naming a flaw", the taxonomy table, as its own lesson), then 45-02 | `open-45-lesson-splits.md` |
| 46-01 length | first-pass time, against 45 minutes | split at "Entering an area: finding and reading" / "Rank–nullity as a tool", or move the Core exercise off the clock (owner rules) | `open-46-lesson-length.md` |
| CP4 part times | both variants, part by part, against the course's estimates | correct the estimates (no split named) | `open-CP4-requests.md` |

## Notes

- Commits are authored `Indicogni LLC <noreply@indicogni.com>`.
- The math package needs `cd math && lake exe cache get` once (about 7 GB).
- Scratch work goes under `.prove-out/scratch/`, never `/tmp`, which ran short of inodes during the build.
- Engine size ceiling is 17,500 lines for Release 3 (`DECISIONS/0000-owner-rulings.md`, addendum 2026-12-10); a consolidation pass back under 17,000 comes before any further engine feature.
- `main` is the working branch from 2026-12-10; `v2` is kept as history. CI (`proofs.yml`) is sharded by package; required checks are `proofs` and `math package`.
