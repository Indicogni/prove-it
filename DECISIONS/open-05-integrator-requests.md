<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Integrator requests from the chapter 05 lead

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: §4, §6.1 and §5 resolved 2026-12-01 by the chapter 05 fixer ("Chapter 05 fixer resolution", below); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); the reading-only row of §1 resolved 2026-12-01 by the owner (DECISIONS/0006 #7); otherwise open question (integrator); the site parts of §3 and §6.5 resolved 2026-11-30 (below). Recorded 2026-11-29 by the chapter 05 lead. Evidence comes from a policy spike: candidate reference solutions for every chapter 05 lesson, graded with `./prove --root <scratch copy> check <ID> --reference` against the current registries and `site/paths.json`.

## 1. Registry and schedule

| Finding | Evidence | Chapter 05 does now | Request |
|---|---|---|---|
| The tactic form `nomatch h` is unknown to the tactic registry; only the term `nomatch` is scheduled (05-03). | "`nomatch h` is unknown to the course registry" | Solutions write `exact nomatch h`. | Keep it term-only (no change), or register the tactic form at 05-03. |
| Arithmetic and order tokens (`+`, `<`, `≤`, `≠`) have no construct entry (tools/ARCHITECTURE.md §8 already lists the gap). | check 12 refuses unregistered syntax in learner lines | Statements that use them are supplied course text, which check 12 does not police; reference solutions never write them. | Register them at the chapter 01 lessons that teach them, so a learner who writes `show x < 0` in a 05 proof is not refused. |
| `∧`, `→`, `¬`, `∀`, `∃` count as introduced at 00-03 (the reading card), so check 12 allows them in any later learner line, including `¬` before 05-03. | `generated/constructs.core.json` `introducedBy` | The briefs keep `¬` out of 05-01 and 05-02 exercises and `↔` out of 05-01 to 05-03. | Decide whether a reading-only introduction should count for the policy. |
| `Or.elim` and `And.left` resolve to constants with no construct entry, so check 12 lets them through. | spike items with `exact Or.elim h …` pass | No required solution uses them; `Or.elim` may appear only in a `:::deeper` fold. | None, unless the integrator prefers explicit rows. |
| A leading-dot name (`.inl`) is refused. | "write the full name `Or.inl` instead of `.inl`" | Every course file writes `Or.inl`, `Or.inr`. | None. |

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #7).** On the row "`∧`, `→`, `¬`, `∀`, `∃` count as introduced at 00-03": a reading-only introduction does not count for the policy in learner regions and reference solutions; there the first introduction that is not reading-only counts (AUTHORING §3.7 rule 5, amended). Course text may still show them from 00-03. The engine carries a reading-only mark into the registry; the integrator marks the 00-03 row.

## 2. Misconception M25 at 05-04

`DECISIONS/0005-split-discrepancies.md` lists "05-04 mentions M25 (revisited); the table places M25 in 04-02 only". Chapter 05 resolves it by a card and a COMMIT distractor in 05-04 tagged `misc=M25`, with the demo `chapters/05-connectives/demos/IffGoals.lean` (anchors `b2`, `c1`) as evidence. That needs no data change. **Request:** if the integrator wants the coverage lint to see it, add `{ "lesson": "05-04", "note": "revisit" }` to `site/misconceptions/M25.json` and the matching entry to 05-04 in `chapters/05-connectives/chapter.json` in one change.

## 3. Local misconception tags

`chapters/05-connectives/chapter.json` now carries `local_tags` (eight tags with belief, truth and first lesson): `and-one-side`, `prove-use-same`, `or-holds-both`, `exfalso-always-safe`, `contradiction-searches`, `iff-is-function`, `contrapositive-is-inverse`, `by-cases-always-classical`. `scripts/ci/split-check.mjs` and the site build accept the file. **Request:** confirm the shape (`{tag, lesson, belief, truth}`) or name the one you want; the reference page may list them.

## 4. Figures revisited from other chapters

Chapter 05 lessons are placed against four figures whose SVGs belong to other chapters and do not exist yet. The site build fails on a `:::figure` with no file, so each 05 lesson adds the directive only when the file exists; until then the integrator pastes it at the place below when the home chapter lands.

| Figure | Home | Lesson and place | Directive |
|---|---|---|---|
| I9 | `chapters/03-statements-are-types/figures/` | 05-01 REASON, after the paragraph that names the `→` and `∧` rows "active since 03-02" | `:::figure I9 caption="What you're looking at: the Curry–Howard table from 03-02; this chapter fills in the ∨, ¬ and ↔ rows." misread="∃ in Prop is data you can extract"` |
| I21 | `chapters/02-data-you-define/figures/` | 05-02 REASON, after the `#print Or` block; and 05-03 REASON, after the `#print False` block | `:::figure I21 caption="What you're looking at: Or and False drawn as trees of constructors, next to List and Nat." misread="only data types are inductive"` |
| I7 | `chapters/04-the-proof-state/figures/` | 05-04 REASON, after the state at `IffGoals@b2` | `:::figure I7 caption="What you're looking at: the goal stack; a tactic acts on the first card unless a combinator says otherwise." misread="a tactic acts on every goal"` |
| I149 | `chapters/03-statements-are-types/figures/` | 05-06 REASON, at the start of the section that separates the three moves | `:::figure I149 caption="What you're looking at: the proof-patterns map from 03-04, with the contradiction, contrapositive and cases rows now active." misread="contradiction and contrapositive are the same move"` |

## 5. The chapter's ℝ live link needs a Mathlib file

§2.7 asks every spine chapter from 03 to 12 for at least one `:::from-math` live-link item that touches ℝ or Mathlib. `{{live <key>}}` resolves `chapters/<key>.lean` or `math/chapters/<key>.lean`, so a Mathlib source must be a committed file of the math package. The math package has no `.lake` on the build machine, so a builder here cannot elaborate one. **Proposal:** a file `math/chapters/05-connectives/live/RealSignSplit.lean` (namespace `RealSignSplit`, `import Mathlib`) holding the sign split over the reals, for example `theorem nonzero_cases (x : ℝ) (h : x ≠ 0) : x < 0 ∨ 0 < x` (one Mathlib lemma, `lt_or_gt_of_ne`, or `rcases lt_trichotomy x 0`) and `theorem ne_zero_of_cases (x : ℝ) (h : x < 0 ∨ 0 < x) : x ≠ 0` (cases, then `ne_of_lt` and `ne_of_gt`). Lesson 05-03's `:::from-math` fold then carries `{{live 05-connectives/live/RealSignSplit#ne_zero_of_cases}}`. Until the file exists and passes in the math package, the fold states the real-number version in words without the link.

## 6. Round-1 fixer additions (2026-11-29)

### 6.1 Borrowed figures I9, I21, I7, I149

The four SVGs still do not exist, so the 05 lessons place none of them, and their IDs were removed from the lessons' front matter (the site lint now warns that front matter and `chapter.json` differ for 05-01 to 05-04 and 05-06; `chapter.json` keeps the placements because the home chapters' `figures.json` lists them and `split-check` requires both sides). **Request:** draw the four SVGs in their home chapters, or give chapter 05 temporary ownership of them. When they exist, chapter 05 adds them to front matter and places them: I9 in 05-01 REASON (after the arrow section), I21 after `#print Or` in 05-02 and after `#print False` in 05-03, I7 at the 05-04 reveal of `constructor`, I149 at the start of 05-06 "Four moves that look alike". Recorded as release blockers in `AUDIT-LOG/05.md`.

### 6.2 Construct rows the round-1 fixes need

`split-check` requires each lesson's `constructs` in `chapter.json` to equal `generated/schedule.constructs.json`, which the integrator owns, so chapter 05 cannot add these itself. Each has a `#check` or `#print` card in `demos/PrintConnectives.lean` and is used today only because check 12 does not police unregistered constants (`DECISIONS/open-05-library-constants.md`).

| Lesson | Construct | Where used | Card |
|---|---|---|---|
| 05-03 | `Int.lt_trichotomy` | `examples/SignSplit.lean` | `#check Int.lt_trichotomy` |
| 05-03 | `Nat.dvd_add` | `examples/NotDivides.lean` | `#check Nat.dvd_add` |
| 05-03 | `≠` / `Ne` (reading "is not equal to", `\ne`) | `examples/SignSplit.lean`, `03-ex2m` | `#print Ne` |
| 05-06 | `Classical.propDecidable` | prose and card in 05-06 | `#check Classical.propDecidable` |
| 05-01 | `Nat.instDvd` (card only, shown with `#print`) | 05-01 two-handed math block | `#print Nat.instDvd` |

### 6.3 `Nat.dvd_trans` is scheduled at 03-04, but taught in 04-04

`generated/schedule.constructs.json` introduces `Nat.dvd_trans` at 03-04 (with `∣`), while `CURRICULUM.md` puts the divisibility chain with `Nat.dvd_trans` in 04-04. Chapter 05 prose now says "the divisibility chain of lesson 04-04". **Request:** decide which lesson owns the card, and align the schedule and the curriculum.

### 6.4 Local tags

`chapter.json` `local_tags` gained `lean-warns-half-right` (05-02), `lean-warns-on-clash` (05-05) and `by-cases-only-bool` (05-06), and `contrapositive-is-inverse` moved its first lesson to 05-05 (its first COMMIT distractor is now 05-05 commit b).

### 6.5 Sticky strip overlaps the Proof Theater controls on phones

Reported by the round-1 beginner reviewer: at phone width the sticky repo strip covers the Next and Previous controls of Proof Theater. The lab captions now say "Step with Next and Previous (or the arrow keys)". **Request (site owner):** keep the lab controls clear of the strip, or collapse the strip by default under 760 px.

## Engine note (engine owner, 2026-11-30)

Two rows of §1 changed with `open-05-library-constants.md`: check 12 now refuses an unregistered library constant in a learner line, so `Or.elim` and `And.left` (written as names, `h.left`; the numeric projection `h.1` stays the projection construct) are refused until they have construct rows, and `Nat.dvd_add`, `Int.lt_trichotomy` and `Classical.propDecidable` would be refused if a learner wrote them. Every chapter 05 reference passes as it is. Registering a constant is a schedule row (`generated/schedule.constructs.json` with the matching `chapter.json` `constructs`) plus a source row in `tools/registry/constructs.core.json` and a demo region in `tools/registry/core/Constructs.lean` (the engine owner adds those two on request). Chapters 01 to 04 will need their constants (`rfl`, `trivial`, `id`, `Nat.succ` …) registered before their items are graded.

## Site parts (site owner, 2026-11-30)

- §3: the reference page lists every chapter's `local_tags` entries of the shape `{tag, lesson, belief, truth}` under "Chapter tags", each with an anchor `#tag-<tag>` and a link to its lesson. Plain-string tags (the site fixture) are accepted and not listed. The shape choice itself stays with the integrator.
- §6.5: below 760 px the repo strip is no longer sticky (it still starts collapsed), so it never covers Proof Theater's controls; checked at 390 px on 05-01.

## Integrator resolution (2026-12-01)

- **§1 nomatch: no change.** `nomatch` stays term-only; solutions write `exact nomatch h`.
- **§1 arithmetic and order: resolved** (`open-01-construct-rows.md`).
- **§1 Or.elim, And.left: no rows.** Check 12 refuses them, as the chapter wants; `h.1` and `h.2` are the course's projections. `And.symm` and `id` likewise stay unscheduled.
- **§2: resolved.** `{ "lesson": "05-04", "note": "revisit" }` is in `M25.json` and in 05-04's `misconceptions`.
- **§3: confirmed.** `local_tags` entries have the shape `{tag, lesson, belief, truth}`; the site lists them on the reference page.
- **§6.2: resolved.** 05-01: `Nat.instDvd`; 05-03: `≠` (registry kind `«term_≠_»`) and `Int.lt_trichotomy`; 05-06: `Classical.propDecidable`; `Nat.dvd_add` at 04-03 (`open-04-integrator-requests.md` §1). The engine registered all five.
- **§6.3: resolved.** 03-04 owns the `Nat.dvd_trans` card (schedule unchanged); CURRICULUM's 03-04 entry names the `Nat.dvd_refl` and `Nat.dvd_trans` cards, and its 04-04 entry says 04-04 uses the card 03-04 introduces.

## Engine owner, owner rulings 0006 (2026-12-01)

**Owner ruling 0006 #7, engine applied (2026-12-01).** A schedule row may mark introductions reading-only: `"reading_only": true` (every item of the row) or `"reading_only": ["def"]` (the listed items). `./prove dev constructs` (and `dev tactics`) carry the mark into `introducedBy` as `"readingOnly": true`; check 12 and every reference run skip such an introduction, and a refusal names only the lessons that are not reading-only ("`¬` … is introduced in 05-03"); the site and `{{name}}` still read the introduction. Build-time `#guard`s in `Common.Registry` and `Prove.Dev.Registry`. The marks themselves are the integrator's (the 00-03 row; `def` at 01-01). Until they land no verdict changes: the decider's run with the five 00-03 introductions removed (ruling 7, evidence) already showed the same verdicts as the real tree.

## Chapter 05 fixer resolution (2026-12-01)

- **§4 and §6.1: resolved.** The four SVGs exist in their home chapters, so the lessons place them and list them in front matter, which now equals `chapter.json`: I9 in 05-01 REASON, after the paragraph that names 03-02's rule (a proof of `A → B` is a function); I21 after the `#print Or` block (05-02) and after the `#print False` block (05-03); I7 in 05-04 after the state at `IffGoals@c1`, one state later than §4 asked, because its caption names a combinator and `<;>` is defined between `@b2` and `@c1`; I149 at the start of 05-06 "Four moves that look alike". Captions and misreads are §4's, with the register's misread spelling for I9 and the I149 caption reworded (next item). `node site/build.mjs` no longer warns that 05 front matter differs from the register placements.
- **§5: resolved.** `math/chapters/05-connectives/live/RealSignSplit.lean` (namespace `RealSignSplit`, `import Mathlib`) holds `nonzero_cases` (`lt_or_gt_of_ne`) and `ne_zero_of_cases` (`rcases`, then `ne_of_lt` and `ne_of_gt`). The math package is now set up on the build machine: the file elaborates with no message under `cd math && lake env lean`, and `./prove dev facts --only 05` reports "goal met: pass" with axioms `propext`, `Classical.choice`, `Quot.sound`. 05-03's `:::from-math` fold carries `{{live 05-connectives/live/RealSignSplit#ne_zero_of_cases}}`. Engine fix needed for this (engine owner to review): `./prove dev facts` made one shard per folder, so `math/chapters/05-connectives/` was a second shard "05" that overwrote `generated/facts/05.json` with its one fact, and each shard's stale-output pass deleted the other's outputs. `tools/Prove/Dev/Facts.lean` now merges a chapter's core and math folders into one shard and looks for an output's source in both packages (about 8 lines). The same applies to chapter 04's proposed `math/chapters/04-the-proof-state/live/RealAddPos.lean`.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (verified): the reading-only mark (0006 #7) and the five registrations of §6.2. No engine item open.
