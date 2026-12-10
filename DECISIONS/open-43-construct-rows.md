<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-43 Construct rows chapter 43 needs

Status: open, **escalated as release-blocking** (2026-12-08, chapter 43 fixer, round 1). Integrator: schedule rows and the matching `constructs` lists in `chapters/43-macros/chapter.json`; engine owner: registry entries for six library constants, which are not part of the escalated request. **Blocking** for every graded item of chapter 43 (each writes `macro`, `notation` or `syntax`), not for the lead's demos. Recorded 2026-12-08 by the chapter 43 lead; lesson builders append the names their items need.

## Evidence

Policy spike on a scratch copy (`.prove-out/scratch/ch43-lead/course`, an rsync of the repository, deleted after the run). The rows below were added to the copy's `generated/schedule.constructs.json` and `chapters/43-macros/chapter.json`, `./prove --root <copy> dev constructs` regenerated the registry, and candidate items were graded with `./prove --root <copy> check <ID> --reference`.

| Candidate (scratch item) | Verdict with the rows |
|---|---|
| `43-02-ex2`: the learner writes `infixr:25 " ==> " => implies` in a gap; a hidden suite states two laws with `==>` | goal met: pass, "hidden checks pass; tactics within the 43-02 policy". The same file with `infixl` fails check 16 (`decide` refutes the hidden law, and "the hidden check … no longer states what the course wrote") |
| `43-03-ex2`: `macro "clamp_cases" : tactic => \`(tactic\| (unfold clamp; grind))`, and `syntax "dvd_close" : tactic` with five `macro_rules` (one recursive, through `Nat.dvd_add`); a hidden suite on unseen goals | goal met: pass, "tactics within the 43-03 policy" (with `requires: [10-03, 10-04]` on 43-03, below). The learner copy with `clamp_cases` expanding to `sorry` fails ("the proof still contains `sorry`") |
| `43-04-ex2`: a formula language with `declare_syntax_cat` and `macro_rules` | refused by check 12 on learner-declared term syntax; engine request, `open-43-engine-requests.md` §1 |

Without the rows, every one of them is refused on the command itself ("`macro` … is not part of the course yet"), as `open-engine-branches.md` §1 records.

## Request

| Lesson | Items | `reading_only` | Text |
|---|---|---|---|
| 43-01 | `macro`, `` `(…) ``, `notation`, `Dvd.dvd`, `Not`, `Ne`, `GT.gt`, `ite`, `HAdd.hAdd` | `true` (the whole row) | "reading only: a `macro` with its term quotation and a `notation`, shown (and supplied in starters) before 43-02 and 43-03 teach them; the constants behind `∣`, `¬`, `≠`, `>`, `if … then … else` and `+` (cards in `demos/CheckCards.lean`)" |
| 43-02 | `notation`, `infix` | none | "`notation` and the operator commands `infix`, `infixl`, `infixr`, `prefix`, `postfix`, each with its precedence" |
| 43-03 | `macro`, `macro_rules`, `syntax`, `` `(tactic| …) ``, `` `(…) `` | none | "`macro`, `syntax` and `macro_rules` for tactics and terms, with tactic and term quotations and `$x` antiquotations" |
| 43-04 | `declare_syntax_cat` | none | "`declare_syntax_cat`: a syntax category for a small language, read by `syntax` rules at chosen levels" |

Counts toward the six (registry `counts`): 43-01 three (reading only), 43-02 two, 43-03 five, 43-04 one. 43-05 introduces nothing.

**Engine owner:** `Dvd.dvd`, `Not`, `Ne`, `GT.gt`, `ite` and `HAdd.hAdd` have no entry in `tools/registry/constructs.core.json`; on the scratch copy `./prove dev constructs` reported "scheduled at 43-01 on a path but has no entry". Each needs a constant entry (meaning: "the function behind `∣`" and so on). `demos/CheckCards.lean` holds the six `#check` cards (§3.7 rule 6). If the entries cannot land, drop the six names from the 43-01 row; the lesson then writes them as code spans in prose and never as `{{name …}}`.

**`requires` (done by the lead).** `chapters/43-macros/chapter.json` now gives 43-01 `requires: [10-03]` (its Core closes clamp goals with `grind`) and 43-03 `requires: [10-03, 10-04]`: the tactic macros of 43-03 to 43-05 and the gate are built from `first`, `try` (10-04) and `grind` (10-03). The math-express variant of `mastery-math` skips 09-01 to 09-06, 10-05, 11-01, 11-02 and 11-04 to 11-06; 45-01 already pulls 10-03 and 10-04 in through the closure, but chapter 43 should not depend on a later chapter's front matter. `split` (09-01, 09-03) stays unavailable on that variant, so no reference solution in chapter 43 uses it (the clamp tactic uses `unfold clamp; grind`).

## What the chapter does now

Demos (not policed) use every command freely. Lesson builders write the items as specified and record, in `AUDIT-LOG/43.md`, that check 12 refuses them until the rows land. Restore step when the rows land: copy the four `constructs` lists into `chapter.json` and each lesson's front matter, run `./prove dev constructs --check`, `node scripts/ci/split-check.mjs` and `./prove check chapters/43-macros --reference`, and append "Chapter applied" here.

## 43-02 (lesson builder, 2026-12-08)

Names the 43-02 items need: `notation` (43-02-ex2m) and `infix`, covering `infixl` (43-02-ex1) and `infixr` (43-02-ex2), exactly the row above; nothing else. On the real tree, check 12 refuses each reference on its command (construct `mixfix` for `infixl`/`infixr`, `notation` for the congruence). On a scratch copy with the four rows added (the six 43-01 constants left out, since they have no registry entry), `./prove --root <copy> check <ID> --reference` prints "goal met: pass … hidden checks pass; tactics within the 43-02 policy" for `43-02-ex1`, `43-02-ex2` and `43-02-ex2m`; `43-02-st` passes on the real tree (it declares nothing). Restore step for 43-02: front matter `constructs: [notation, infix]` in `lessons/02-notation-and-infix.md` together with `chapter.json`.

## Lesson builder 43-01 (2026-12-08)

43-01's items need no further names. Observation for the integrator: check 12 judges only the learner's regions, so the supplied `macro` (`spec_for` in `43-01-ex2`), `notation` (`≡ [MOD n]` in `43-01-ex2m`) and `ite` written in a locked statement (`43-01-ex1`) already pass `--reference` at 43-01 without the rows (verdicts in `AUDIT-LOG/43.md`, 43-01 entry). The reading-only row is still needed for prose that cites the six constants with `{{name …}}`; until their registry entries land, 43-01 writes them as code spans.

## 43-04 (lesson builder, 2026-12-08)

The items of 43-04 need the 43-03 row (`syntax`, `macro_rules`, `` `(…) ``) and the 43-04 row (`declare_syntax_cat`), nothing else; `43-04-st` needs no row. Lesson front matter keeps `constructs: []` until the rows land. Restore step for 43-04: set `constructs: [declare_syntax_cat]` in `chapters/43-macros/lessons/04-syntax-categories.md` and in the 43-04 entry of `chapter.json`, then `./prove check 43-04 --reference` (its items still need `open-43-engine-requests.md` §1 and §2 before they pass). Spike note: with the six 43-01 constants in the 43-01 row, `./prove dev constructs` on the scratch copy refused to write `constructs.core.json` at all, so the 43-03 and 43-04 rows had no effect until those six were dropped from the copy.

## 43-03 (lesson builder, 2026-12-08)

The items of 43-03 need exactly the 43-03 row (`macro`, `macro_rules`, `syntax`, `` `(tactic| …) ``, `` `(…) ``) and the tactic entry `macro-defined`, which already has its row. Constants inside the learner's rules are all on every path (`Nat.dvd_refl` 03-04, `Nat.dvd_trans` 03-04, `Nat.dvd_add` 04-03, `Nat.mul_comm` 07-02, `Nat.dvd_mul_right` 10-01; tactics `unfold`, `simp only … at *`, `grind`, `decide`, `rw`, `apply`, `exact`, `intro`, `<;>`, `constructor`, `assumption`). On the real tree `--reference` is refused by check 12 on the command (`macro` for 43-03-ex1 and -ex2; `syntax` and every `macro_rules` for -ex2m and -ex3); `43-03-st` (the `macro` is in the supplied part) passes today. On a scratch copy with the rows (43-01 row without its six constants), all five pass `--reference` with "tactics within the 43-03 policy" (verdicts in `AUDIT-LOG/43.md`, 43-03 entry). Restore step for 43-03: set `constructs: [macro, macro_rules, syntax, "`(tactic| …)", "`(…)"]` in `lessons/03-macro-and-macro-rules.md` (quoted, as BUILDER-NOTES asks) together with the 43-03 entry of `chapter.json`, then `./prove check 43-03 --reference`.

## Gate builder (2026-12-08): items waiting on these rows

`43-gate`, `43-gate-twin`, `43-review`, `43-ai1` and `43-mx` use `notation` or `infix`, `macro`, `syntax`, `macro_rules` and the tactic quotation, and are graded at lesson 43-05's policy. In the repository, `./prove check 43-gate --reference` prints seven policy lines of the form "`macro_rules` is not part of the course yet …" (`notation`, `macro`, `syntax`, `macro_rules` twice, the quotation `quot` twice). On a scratch copy with the four rows above added (`.prove-out/scratch/ch43-gate/course`, deleted after the run), every one of the five references prints "goal met: pass … tactics within the 43-05 policy". Until the rows land, `node scripts/ci/gate-attacks.mjs --only 43` reports one error: the honest variant `solutions/chapters/43-macros/gate/accepts/A1` is refused by check 12 only (it passes on the scratch copy). Restore step for these items: none beyond the one above; rerun `node scripts/ci/gate-attacks.mjs --only 43` and expect "0 errors".

## Fixer round 1 (2026-12-08): escalation, confirmed by the master arbiter

- 2026-12-08: the master arbiter confirmed the block (accepted review finding 1 of round 1, which merged the engineer, lean-truth, pedagogy and spec-auditor criticals): on the real tree, check 12 refuses the command itself in `43-02-ex1`, `-ex2`, `-ex2m`, `43-03-ex1`, `-ex2`, `-ex2m`, `-ex3`, `43-04-*`, `43-mx`, `43-gate`, `43-gate-twin` and `43-review`, and `gate-attacks --only 43` refuses the honest variant `A1`. None of these items can be passed until the rows land, and the chapter is not reported as passing.
- **Escalated to the integrator as release-blocking:** the three rows below, plus the 43-01 reading-only row without the six constants (`Dvd.dvd`, `Not`, `Ne`, `GT.gt`, `ite`, `HAdd.hAdd`), which have no registry entry and, kept in the row, stop `./prove dev constructs` from writing `constructs.core.json` at all (43-04 builder, above). 43-01 cites them as code spans.

| Lesson | Items | `reading_only` |
|---|---|---|
| 43-01 | `macro`, `` `(…) ``, `notation` | `true` |
| 43-02 | `notation`, `infix` | none |
| 43-03 | `macro`, `macro_rules`, `syntax`, `` `(tactic| …) ``, `` `(…) `` | none |
| 43-04 | `declare_syntax_cat` | none |

- Evidence this round (scratch copy `.prove-out/scratch/fix43/course`, the rows above for 43-02 to 43-04 added to its `generated/schedule.constructs.json` and `chapter.json`, then `./prove --root <copy> dev constructs`): `./prove --root <copy> check <copy>/chapters/43-macros --reference` passes every item except the three of 43-04 (engine §1 and §2, `open-43-engine-requests.md`); `CI_LINT_ROOT=<copy> node scripts/ci/gate-attacks.mjs --only 43` → "0 errors, 0 warnings".
- **Restore step, unchanged, to run when the rows land:** copy the lists into `chapter.json` and each lesson's front matter (43-02 `[notation, infix]`; 43-03 `[macro, macro_rules, syntax, "`(tactic| …)", "`(…)"]`; 43-04 `[declare_syntax_cat]`), then `./prove dev constructs --check`, `node scripts/ci/split-check.mjs`, `./prove check chapters/43-macros --reference`, `node scripts/ci/referenced-items.mjs --core --chapters 43` and `node scripts/ci/gate-attacks.mjs --only 43`; expect 0 errors outside 43-04, and append "Chapter applied" here.

## Fixer round 2 (2026-12-08): block re-confirmed

- 2026-12-08, round 2: the rows have not landed and the block stands. Real tree: `./prove check chapters/43-macros --reference` → "0 in starter state, 48 passed, 26 as expected, 14 not met" (47 passed and 24 as expected in the round-2 brief; three demo files were added this round), the 14 being `43-02-ex1`, `-ex2`, `-ex2m`, `43-03-ex1`, `-ex2`, `-ex2m`, `-ex3`, `43-04-ex1`, `-ex2`, `-ex2m`, `43-mx`, `43-gate`, `43-gate-twin`, `43-review`, each refused only by check 12 (76 policy lines, no other failed check); `referenced-items --core --chapters 43` → "76 errors"; `gate-attacks --only 43` → "1 errors" (A1 refused on check 12). Scratch copy with the rows (`.prove-out/scratch/fix43r2/course`): "59 passed, 26 as expected, 3 not met", all three in 43-04 and all on `open-43-engine-requests.md` §1 and §2; `gate-attacks --only 43` on the copy → "16 attacks run, 1 accepted variants run, 0 failed". The chapter is not passing and is not reported as done. Restore step unchanged (section above); run it when the rows land.

## Integrator resolution (Mastery fixes, 2026-12-09)

Landed: 43-01 (`macro`, `` `(…) ``, `notation`, reading only; the six constants left out as the fixer asked), 43-02 (`notation`, `infix`), 43-03 (`macro`, `macro_rules`, `syntax`, `` `(tactic| …) ``, `` `(…) ``), 43-04 (`declare_syntax_cat`), with the same lists in `chapter.json` and each lesson's front matter. With the engine's file syntax (open-43-engine-requests §1, §2): `./prove check 43 --reference` 31 passed, 0 not met; `--gate 43` and its twin goal met; `./prove check rep-18 --reference` goal met; `gate-attacks --only 43 --core`: 16 attacks, 1 accepted variant, 0 failed; `referenced-items` 0 refused. No status note was needed in the chapter README or on /mastery/. Rep 18 is open again (`drills/README.md` table row and the rep's README).
