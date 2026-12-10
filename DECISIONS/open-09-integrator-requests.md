<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09 Integrator requests for chapter 09: schedule rows verified, the 09-06 construct row, and the 09-06 budget

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: §6 resolved 2026-12-01 by the chapter 26 fixer ("Chapter 26 fixer", below); engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open (schedule integrator; site owner for §2). §1 and §2 are **blocking** for chapter 09's definition of done (§16.2); §3 is not. Recorded 2026-12-01 by the chapter 09 integrator. Site requests resolved 2026-12-01 by the site owner (2; a note under each).

## 1. The schedule rows of `open-09-registry.md` are the only thing between 13 references and a pass

**Evidence.** On the repository's own `generated/`, `./prove check <ID> --reference` prints "goal not met" for 11 items and both gate references, and every finding is a `policy:` line naming a row of `open-09-registry.md` or of the rows it points to (`open-02-registry.md`, `open-01-construct-rows.md`):

| Item | Refused |
|---|---|
| 09-01-ex3 | `Nat.dvd_zero`, `Nat.dvd_mod_iff` |
| 09-02-ex1, 09-02-st | `List.mem_cons` |
| 09-03-ex2, 09-03-ex2m, 09-mx | `split` at 09-03 on the Essentials path |
| 09-03-st | `Nat.mod_lt` |
| 09-04-ex2 | `«term_+_»` |
| 09-05-ex2m | `«term_*_»`, `«term_+_»` (fixer round 1: the item was redesigned and now passes on the real registry) |
| 09-06-ex2m | `Nat.gcd`, `Nat.gcd_dvd_left`, `Nat.gcd_dvd_right`, `Nat.dvd_gcd` |
| 09-ai1 | `Option.some`, `«term_%_»`, `«term_+_»` |
| gate (`--gate 09 --reference`) | `List.mem_cons`, `split` at 09-03, `«term_*_»`, `«term_∈_»` (the `mem-term` row) |
| gate twin (`--gate 09 --twin --reference`) | `List.mem_cons`, `split` at 09-03, `«term_*_»`, `«term_∈_»` |

On a scratch copy (`.prove-out/scratch/09-integrator/course`) whose `generated/constructs.core.json` carries every JSON row of `open-02-registry.md` and `open-09-registry.md` §3, and whose `generated/tactics.core.json` lists `split` at 09-03 for every path, all 13 print "goal met: pass"; both gates add "hidden checks pass … tactics within the 09-03 policy". Gate mutants M1 to M6 on that copy each fail for the reason in their `WHAT.md` (M1 `sorry`, M2 declared `axiom` in helpers, M3 statement lock, M4 `fun_induction` off the Essentials path, M5 definition body changed, M6 `List.mem_cons_self` not introduced).

**Request.** Land the rows; then re-run `./prove check chapters/09-recursion-and-specs` and the 13 references. No chapter file needs to change when they land, except `{{name …}}` for the constants that the lesson entries list as code spans.

## 2. 09-06 `constructs`: the one lint error left in chapter 09

`node site/build.mjs` reports exactly one error in `chapters/09-recursion-and-specs`, and `./prove dev gen --check` exactly one problem: the 09-06 front matter leaves out `#[…]`, `a[i]?` and `a[i]!`, which the flow-list parser refuses (`open-09-06-front-matter-constructs.md` §1, the same cause as `open-02-01` and `open-02-02`). The integrator kept `chapter.json` as the schedule says rather than respelling the three tokens on its own, because the respelling has to change the schedule and the registry rows together, and chapters 02 and 09 should get one answer. **Request:** pick the parser fix or the respelling once for both chapters.

**Site owner, 2026-12-01: resolved.** Site half: as `open-02-01-front-matter-constructs.md`.

## 3. 09-06 has eight constructs that count toward the six

`def main : IO Unit`, `Array`, `#[…]`, `a[i]?`, `a[i]!`, `lake new`, `lake build`, `lake exe` are not library constants (§3.7 rule 1). The three `lake` entries are shell commands that no Lean file can contain. **Proposal:** register them as reading-only rows that do not count, or drop them from the schedule and let the lesson teach them in prose (it already does). Either brings 09-06 to five.

## 4. M1 placement for the 09-06 preview (fixer round 1)

**Evidence.** CURRICULUM assigns M1 ("If Lean accepts my file, my program or theorem is correct.") a preview in chapter 09, and `site/misconceptions/M1.json` lists placements 00-04 (preview), 12-01, 33-01 and 45-02 only. Fixer round 1 tags the distractor "The whole program's output" of 09-06 commit b `misc=M1`.

**What the chapter does now.** Only the commit tag; no `:::misconception M1` callout, because its placement would not be in `M1.json`.

**Request.** Add `{"lesson": "09-06", "note": "preview"}` to the `placements` of `site/misconceptions/M1.json`. The chapter can then add a short `:::misconception M1` callout after the reveal of commit b, next to figure I69.

## 5. The `my-proofs` template's lakefile comment (for the template owner)

**Evidence.** 09-06 LAB step 2 asks learners to uncomment the executable block of `my-proofs/export/lakefile.toml` and point `root` at their module. The template's comment (`my-proofs-template/core/export/lakefile.toml`, lines 15-18) reads "An executable, for example the program of lesson 09-06 (its `def main : IO Unit` in Main.lean)" with `root = "MyProofs.Main"`, while the lesson copies `SortLines.lean` and sets `root = "MyProofs.SortLines"`; a learner who follows the comment points `root` at a module that does not exist.

**Request.** Make the comment generic: "each file `X.lean` in `my-proofs/` becomes the module `MyProofs.X`; set `root` to the module whose `main` you want to run". The lesson now says the same sentence itself, so the chapter does not depend on the change.

## 6. Figure I63 is now chapter 09's number-line picture (fixer round 2)

**Evidence.** Review round 2 found that the old I63 (a branching state graph with a fuel frontier) matched nothing in 09-04: `searchUpTo` scans a number line and `collatzFuel` follows one walk. Fixer round 2 redrew `chapters/09-recursion-and-specs/figures/I63-bounded-exploration-frontier-versus-out-of-fuel.svg` as three strips of cells from `n` to the bound (found, exhausted, out of fuel), and set its misread in `figures.json` and in the 09-04 directive to "no answer found means none exists".

**Request.** `figures.json` still lists the 26-02 placement ("I63 revisited"). When chapter 26 is built, it should draw its own graph version as `I63b` (or a new number) for state machines, rather than reuse the number-line drawing; the misread fits both.

## Integrator resolution (2026-12-01)

- **§1: resolved.** The rows landed; `./prove check chapters/09-recursion-and-specs --reference` reports 0 not met.
- **§3: resolved** (duplicate of `open-09-06-front-matter-constructs.md` §1).
- **§4: resolved.** `{ "lesson": "09-06", "note": "preview" }` is in `M1.json` and in 09-06's `misconceptions`; the chapter adds its callout.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§5:** **Resolved** with open-09-06-template-comment.

## Chapter 26 fixer (2026-12-01)

- **§6: resolved.** Chapter 26 has no lessons yet, so the figure is drawn and registered ahead of the lesson. New `chapters/26-state-machines/figures/I63b-model-checker-frontier-versus-out-of-fuel.svg` (7.0 KB, classes from `figures.css` only, `validateFigure` and `figureWarnings` report nothing): three small state graphs read from a start state, one per answer of 26-02's breadth-first checker. A violation with its trace drawn as an accent line to a bad state; complete, with the reached set boxed and the bad state outside it with no arrow in; out of fuel, with a dashed cut and a "?" state past it. The legend lists only marks the drawing uses. Register row `I63b` ("Bounded state exploration: a trace, complete, or out of fuel", form S, misread "no violation found means safe") is in chapter 26's `figures/figures.json` and `figures_home`; 26-02's `figures` in `chapter.json` now name `I63b`; the 26-02 placement is gone from I63's row in `chapters/09-recursion-and-specs/figures/figures.json`, so I63 is 09-04's alone. `CURRICULUM.md` (26-02 line and chapter 26 figure list) says I63b. The 26-02 builder places it with `:::figure I63b` and may adjust the three answer words to the lesson's constructor names. Rendered standalone at 390 px, light and dark. `split-check`: all data files agree.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §5 done (2026-12-01). No engine item open.
