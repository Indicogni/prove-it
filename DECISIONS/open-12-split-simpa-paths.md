<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-12 `split` and `simpa` across paths, CP1 on Essentials, and constructs in cited files

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open question (owner), §1; integrator note, §2; engine request, §3. Not blocking. Recorded 2026-12-01 by the chapter 12 fixer (round 4), from the merged Essentials and math-express review of chapter 12.

## 1. A path-aware tactic policy (owner ruling)

**Evidence.** `split` (09-01, 09-03) and `simpa` (10-05) are accepted at 11-02 and refused at 11-03, 12-01, 12-02, 12-03, 12-05 and 12-06, because the Mathematics express path runs through those lessons and skips 09 and 10-05, and AUTHORING §3.7 (§4.3: "introduced in that lesson or an earlier lesson on every path through it") takes the intersection over every path. An Essentials learner, who met both tactics, is refused at 12-03-ex2, an exercise about an `if`. Scratch learner walk (`.prove-out/scratch/fix12-r4/course`):

```text
policy: `split` is introduced in 09-01, 09-03, which the mastery-math and math-express paths through lesson 12-03 do not include, so it cannot be used here; split the `if` yourself with `by_cases h : c` (`c` its condition), then close each case with `simp [f, h]` (`f` the function that holds the `if`) (line 21, TryWithdraw.tryWithdraw_pays)
```

**What the course does now.** The rule stays. The refusal names an alternative that is available on every path (`Grade.tacticAlternative`: `by_cases` and `simp` for `split`; `simp … at h ⊢` and `exact h` for `simpa`), only when every tactic it names is available at the lesson. 11-03 and 12-01 PRACTICE say which lessons refuse the two tactics and what to write instead. Every reference solution of 11-03 to 12-06 passes `--reference` without them (12-04-ex1 uses `split`; 12-04 is not on math-express, so it is accepted there).

**Question for the owner.** Should the policy be decided per learner path (the path in `.prove-out/path.json`), so that an Essentials learner keeps `split` after 11-02? That would change §3.7's "every path" rule and make a check's verdict depend on local state; the current reading keeps one verdict per item.

## 2. CP1 on the Essentials path (integrator note)

`site/paths.json` puts CP1 on the core paths and on math-express, not on Essentials, while CP1's README addressed Essentials learners. The chapter side now says CP1 is for the core paths and Mathematics express and optional on Essentials (`chapters/07-equality/README.md`, `checkpoints/CP1-after-07/README.md` "Who this is for"). `paths.json` was not changed. If the integrator prefers, an `optional` CP1 step on `essentials` would let `./prove next` offer it.

## 3. Constructs in files a lesson cites (engine request)

Check 12 polices graded items only. Examples and demos a lesson sends the learner to used constructs the route never teaches: `let` (02-06, skipped by Essentials and math-express) in `examples/SortStatements.lean`, `demos/SortSieve.lean`, the 12-01 lab mutant M4 and `09-recursion-and-specs/demos/AckermannTotal.lean`; `subst` (21-02) in `demos/EquivalentInsert.lean`. All are rewritten (round 4). **Request:** a lint, under `./prove dev facts` or `node site/build.mjs`, that runs the construct and tactic budget of the citing lesson over every file the lesson cites (`{{fact …}}`, `:::lean src=`, `:::expected`, `:::state`, "Open `…`"), outside `-- @readonly` regions.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §3 (a lint that runs the citing lesson's construct and tactic budget over every file a lesson cites): **deferred, later**. Reason: not needed before Mastery (no Mastery chapter is written yet, and the cited files of 12 were rewritten); about 60 lines across `dev facts` and the site, with the consolidation pass after Release 3. §1 stays the owner's question.
