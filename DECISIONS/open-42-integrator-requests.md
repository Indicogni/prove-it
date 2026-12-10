<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-42 Integrator requests from the chapter 42 lead

Status: **open**. Recorded 2026-12-08 by the chapter 42 lead. Construct rows are proposals (AUTHORING §16.1); lesson builders put the same lists in front matter once the rows exist.

## 1. Construct rows

**Evidence.** `generated/schedule.constructs.json` has no row for 42-0x. `tools/registry/constructs.core.json` already holds `attr-deprecated` (meaning "(42-04, 46-02)"), `attr-reducible` and `attr-irreducible` (meaning "(41-04)" and "(41-04, 42-02)"), and the non-counting Lake commands of 09-06 as a pattern.

**What the chapter does now.** `chapter.json` keeps `constructs: []` for every 42 lesson so that `split-check` stays green; the lesson builders write the lists below in a comment of their AUDIT-LOG entries until the rows land.

**Request.** Add these rows (and registry entries where missing):

| Lesson | Items | Counts | Notes |
|---|---|---|---|
| 42-01 | `diagnostics`, `profiler`, `maxHeartbeats` | no (options, like `autoImplicit`) | written after `set_option` (01-04); learners may type them while exploring, no graded item requires them |
| 42-02 | `attr-irreducible` | yes | only if 41-04 does not take it; the registry meaning names 41-04 first. If 41-04 introduces it, 42-02 has no new construct |
| 42-03 | `module`, `public`, `public section`, `public import`, `import all`, `attr-expose` | reading only (§1 of `open-42-engine-requests.md`: no graded learner file can start with `module` yet) | kinds to confirm in a registry demo; `demos/ModulePrivate.lean`, `demos/ModuleExpose.lean` and `demos/PublicImport.lean` elaborate each one |
| 42-03 | `lake test`, `lake lint`, `lake shake` | no (terminal commands, as `lake new`) | |
| 42-04 | `attr-deprecated` | yes | `demos/DeprecatedRename.lean`; the learner writes it in 42-04's Core item |
| 42-04 | `lake update` | no | |

## 2. The closure cost of 42's `requires`

**Evidence.** 42-01 now `requires: [11-06]` and 42-02 `requires: [10-03]`. `./prove path mastery-math --list` (variant 3, through math-express) inserts `02-06 10-03 10-04 11-06 12-04` before 40-00; 10-03 and 10-04 were already pulled by 45-01, 12-04 by 45-02, so 42 adds 11-06 only.

**Why.** 42-01 builds on 11-06 (dagger names and `rename_i`, "raising `maxHeartbeats` is not a fix" with M77's first callout, the minimal working example that 42-05 revisits). 42-02 tags lemmas `@[grind]` and runs `grind` (10-03). Without them the math-express Mastery path would meet `rename_i`, `trace_state` and `grind` first in 42.

**Request.** Check the generated hours for `mastery-math` after the merge; nothing else is needed.

## 3. Figures borrowed and shared

- **I157** (transparency levels, home 41-04) is placed in 42-02 as a revisit. If chapter 41 has not drawn it when 42-02 is built, 42-02 leaves the directive out and records it here: `:::figure I157 caption="What you're looking at: which tactics may unfold a definition at each transparency level; 42-02 adds the sealed level clients should meet." misread="sealing hides the definition from every tactic"`, inserted after the `SealedRemaining` example.
- **I113** (blueprint declaration graph, home 36-05) is placed in 42-05. Software-path learners have not seen it, so 42-05 teaches blueprints from zero before showing it.
- **I120 and I164** are registered as S and G. No generator exists for an import graph or a heartbeat breakdown; 42-03 and 42-01 ship the S part (a concept drawing without counts) and pair it with generated data (`:::deps` of a small development for 42-03, the pinned `demos/WhereTheWorkWent.lean` for 42-01). **Request:** change the register's form for I120 and I164 to `["S"]`, or keep G and treat `open-42-engine-requests.md` §3 as the generator request.

## 4. Two curriculum wordings the pin contradicts

- CURRICULUM 42-01 says Mathlib's `count_heartbeats in`; on the pinned Mathlib the command is `#count_heartbeats in` (`math/.lake/packages/mathlib/Mathlib/Util/CountHeartbeats.lean`, `elab "#count_heartbeats " … "in"`). **Request:** respell it in CURRICULUM.md.
- CURRICULUM 42-03 lists the module system as `module`, `public import`, `import all`; it works on this pin without an experimental option (scratch Lake project, `lake build`; and the three demos above). Lessons may teach it as current, not experimental.

## 5. From the 42-01 builder (2026-12-09)

- **Construct rows.** 42-01 keeps `constructs: []`. When §1's rows land, its list is `[diagnostics, profiler, maxHeartbeats]` (non-counting options; no graded item requires them). `repeat` and `iterate` already have tactic rows at 42-01.
- **Generated files.** 42-01 adds two commits and two cards: `chapters/42-proof-engineering/PREDICT.md`, `solutions/chapters/42-proof-engineering/PREDICT-ANSWERS.md`, `drills/CARDS.md` and `generated/short-urls.json` are stale until `./prove dev gen` runs. The builder did not run it, because it rewrites files of other chapters; `./prove dev gen --check` reports nothing else for 42-01.
- **Gate builder, names to avoid** (proved in 42-01's items and demos, in addition to the lead's list): `refund_bound_three`, `reset_then_charge`, `double_refund`, `limit_replay`, `limit_apply_v1`, `limit_apply_v2`, `tri_add`, `tri_add_le_below_30`, `tri_1000`.

## 6. From the 42-02 builder (2026-12-09)

- **Construct rows.** 42-02 keeps `constructs: []`. `DECISIONS/open-41-construct-rows.md` puts `attr-irreducible` at 41-04, so 42-02 has no new construct once that row lands. If 41-04 does not take it, 42-02's list is `[attr-irreducible]` (§1). The `simp [-l]` erase form passed the 42-02 tactic policy on the pin (42-02-ex1 learner walk), so no tactic row is needed.
- **I157 not placed.** Chapter 41 has not drawn I157 (`chapters/41-under-the-hood/figures/` holds no SVG). 42-02 lists `I157` in its front matter, as `chapter.json` does, and leaves the directive out. Insert it in `lessons/02-designing-a-lemma-api.md`, section "Characterizing lemmas and sealing", directly after the fence with the two passing proofs from `demos/SealedRemaining.lean` (before the paragraph that starts "If you picked \"none of them\""), with the text recorded in §3.
- **Local tag instead of M44 in commit a.** The brief asked for `misc=M44` on the distractor "`simp` keeps trying lemmas until the goal closes". M44's placements (`site/misconceptions/M44.json`) do not list 42-02, and the lint refuses a tested M-ID without a placement; that file is global data. 42-02 uses a new local tag, `simp-searches-to-close` (added to `chapter.json` `local_tags` in the same change), whose belief matches the distractor more closely than M44's "simp is magic and always safe". **Request (optional):** if the integrator prefers M44, add `{ "lesson": "42-02", "note": "revisit" }` to M44.json and to 42-02's `misconceptions` in `chapter.json`, and switch the tag in commit a.
- **New course library module.** 42-02-ex2m uses `libs = ["TriSealed.v1", "TriSealed.v2"]`, a module name outside the chapter list (`QuotaLib`, `QuotaKit`, `QuotaSealed`, `StockLib`, `OddSumLib`). Reason: with the brief's in-file sealed library, `unfold tri` followed by `omega` or `decide` proved every client fact, so the math variant did not test the Core skill (survive a change of body). Two versions (closed form; recursion, sealed after its lemma is proved) make unfolding proofs fail on one of them, as in 42-02-ex2.
- **Generated files.** 42-02 adds two commits and two cards; `PREDICT.md`, `PREDICT-ANSWERS.md`, `drills/CARDS.md` and `generated/short-urls.json` are stale until `./prove dev gen` runs (not run by this builder, as in §5).
- **Gate builder, names to avoid** (proved in 42-02's items and demos): `remaining_three_charges`, `remaining_charge_after_reset`, `remaining_charge_le_self`, `remaining_charge_example`, `remaining_charge_charge`, `remaining_charge_of_le`, `witness_charge_of_le`, `tri_seven`, `tri_add_two`, `tri_add_tri_succ` (consecutive triangular numbers sum to a square; close to, but not, the OddSumLib twin's sum of odd numbers), `remaining_charge_swap`, `two_mul_tri_succ`, `tri_four`, `tri_le_tri_succ`.

## 7. From the 42-03 builder (2026-12-09)

- **Construct rows (reading only), as §1 proposes:** `module`, `public`, `public section`, `public import`, `import all`, `attr-expose`; non-counting `lake test`, `lake lint`, `lake shake`. 42-03's front matter keeps `constructs: []` until they exist. No graded 42-03 learner file writes any of them; the library variants under `solutions/…/03-*/libs/` do, and they are compiled by check 19, not judged by check 12.
- **Library module names.** 42-03 adds `QuotaKit` (items 42-03-ex1, 42-03-ex2, 42-03-st; version 1 an ordinary file with the helper `gapOf`, version 2 a `module` file with a private helper, a fold for `replay` and the event `refund n`) and `TriKit` (42-03-ex2m; version 2 computes `tri` by `n * (n + 1) / 2`). The brief's list of module names did not include `TriKit`.
- **Names proved here, for the gate builder to avoid:** `charge_fits`, `nothing_left` (42-03-ex1), `replay_append`, `remaining_after_charge`, `used_after_reset` (42-03-ex2), `tri_add`, `tri_two_mul`, `tri_le_tri` (42-03-ex2m), `charge_exhausts` (42-03-st and `demos/ClientInternals.lean`), and in `math/…/demos/MinImports.lean` `sum_range_doubled`, `two_le_prime`, `dvd_sum`.
- **Generated files left stale on purpose:** `chapters/42-proof-engineering/PREDICT.md` and its answers file, which `./prove dev gen` rewrites with every chapter's; the integrator's next `dev gen` picks up 42-03's two commits.

## 8. From the 42-04 builder (2026-12-09)

- **Construct rows.** As §1 proposes: `attr-deprecated` (counts) and `lake update` (non-counting) at 42-04. 42-04's front matter keeps `constructs: []` until they exist. After the fallback of `open-42-engine-requests.md` §9 (a), no graded 42-04 learner file writes `@[deprecated]`; the lesson shows it in pinned demos and the library variants under `solutions/…/04-*/libs/` use it (compiled by check 19, not judged by check 12). The row is still right for 42-04, where the attribute is taught.
- **The release-candidate workflow.** AUTHORING §11 specifies `rc-canary.yml`; `.github/workflows/` does not have it yet. 42-04 says the course's CI "is designed with one" and links nothing. When the workflow exists, link it in the REASON paragraph on release candidates (lesson 42-04, section "An upgrade, step by step").
- **Library module names.** 42-04 uses `QuotaLib` (42-04-ex1: versions 2 and 3; 42-04-ex2: versions 1, 2 and 3, a different lineage from 42-01's version 2), `TriLib` (42-04-ex2m) and `TriSumLib` (42-04-ex3, math package). The brief's list did not include `TriLib`/`TriSumLib` as `libs` module names.
- **Names proved here, for the gate builder to avoid:** `charge_three`, `charged_remaining_le` (42-04-ex1); `charge_comm`, `remaining_two_charges_le`, `remaining_two_charges`, helpers `merge_charges`, `remaining_le_limit'` (42-04-ex2); `dvd_tri_two_mul`, `succ_dvd_tri_two_mul_add_one`, helpers `tri_two_mul`, `tri_two_mul_add_one` (42-04-ex2m); `remaining_reset_charges` (42-04-st, `demos/RenameOnV2.lean`, `demos/RenameOnV3.lean`); `remaining_le_add` (demos); `two_mul_sum_range`, `not_sum_le_two_mul` (42-04-ex3); `tri_eq_sum_range` (its library).
- **New demos (owned by 42-04):** `demos/RenameOnV2.lean` (warnings pinned; the lesson's Proof Theater model), `demos/RenameOnV3.lean` (unguarded, `expect = "error unknown-identifier"`), `demos/Lean4Name.lean` (`#check Nat.le_succ` pinned).
- **42-ai1.** The lesson previews the AI item by its ID in REASON ("Never weaken a statement to finish an upgrade") and PRACTICE, and leaves an HTML comment in HINTS.md's 42-04 section where its four hints go.
- **Generated files left stale on purpose:** `chapters/42-proof-engineering/PREDICT.md` and its answers file, rewritten by the integrator's next `./prove dev gen`.

## 9. From the 42-05 builder (2026-12-09)

- **Construct rows.** 42-05 adds none: `constructs: []` and `introduces: []`. Its files use only tactics and constants introduced on every Mastery path (check 12 passes on every item's reference).
- **Local tags added** to `chapter.json`: `sorry-blocks-use` (COMMIT a, as the brief asked) and `paraphrase-is-enough` (COMMIT b). COMMIT b also uses 11-01's `lean-is-wrong` and 11-06's `more-context-helps`; COMMIT a uses 11-04's `plan-is-proof`.
- **M1 not tested here.** The brief's COMMIT a gave the distractor "accepts `main_bound` and it is proved" `misc=M1`. The lint requires a placement for 42-05 in `site/misconceptions/M1.json` (global data, outside this builder's files), so the distractor uses `plan-is-proof` (11-04: "Once a top-down plan checks, the theorem is proved"), which names the same belief at this scale. **Request (optional):** add `{ "lesson": "42-05", "note": "revisit" }` to M1 and its chapter.json entry, then switch the tag back.
- **Figures.** I113 is placed as the brief said. Two new S figures are registered in `figures/figures.json` and `chapter.json` (`figures_home`, lesson 42-05): I4251 (shrinking a failure to a minimal working example) and I4252 (what each CI check catches). The numbers follow the 36 pattern (`I36nn`) in a 42-05 block to avoid collisions with parallel builders; renumber freely. I155 (11-06's MWE figure) would fit 42-05's MWE section as a revisit, but its placement lives in chapter 11's register; not placed.
- **Blueprint data.** Two Blueprint Viewer models: `labs/models/blueprint-viewer/42-05-event-log.json` (the LAB) and `42-05-tri-bound.json` (a `:::deps` stage in the math half of REASON); `./prove dev labs` wrote `generated/deps/` for both.
- **42-mx.** Built by the gate builder (`exercises/mx-vectors-across-versions`, `lesson: 42-05`); the lesson's PRACTICE lists it. Its four hints are not in HINTS.md yet (`node site/build.mjs` reports "missing ### 42-mx hint 1–4").
- **Generated files left stale on purpose:** `chapters/42-proof-engineering/PREDICT.md` and its answers file (two new commits), rewritten by the integrator's next `./prove dev gen`.
- **Names proved here, for the gate builder to avoid:** `limit_apply`, `remaining_le_limit`, `limit_replay`, `remaining_replay_le` (examples `EventLog*`); `two_mul_tri`, `tri_le`, `tri_between` (examples `TriBound*`); `charge_within` (fails on purpose, `demos/WithinAfterCharge.lean`), `within_reset`; `log_bound` (sorry), `main_bound` (`demos/SorryDownstream.lean`); `day_end` (`demos/DayEndStuck.lean`, `05-st`); `used_apply_le`, `used_replay_le`, `used_after_log` (05-ex2); `two_mul_tri`, `three_dvd_mul_succ`, `three_dvd_tri` (05-ex2m).

## 10. Chapter 42 integrator pass (2026-12-09)

- **§3 I157: chapter applied.** Chapter 41 has drawn I157 (`chapters/41-under-the-hood/figures/I157-transparency-levels.svg`; its register row already lists 42-02). The directive is inserted in `lessons/02-designing-a-lemma-api.md` at the recorded point, after the fence with the two passing proofs from `demos/SealedRemaining.lean`. Deviation from §3's text: the `misread=` is the register's ("if `rfl` fails the terms are different"), as BUILDER-NOTES requires, and the caption describes the figure as drawn (three levels, no separate sealed level).
- **§5 to §9 generated files: applied.** `./prove dev facts --only 42` and `./prove dev gen` ran; `PREDICT.md`, `PREDICT-ANSWERS.md`, `drills/CARDS.md` and `generated/short-urls.json` now hold chapter 42's ten commits and ten cards. `./prove dev gen --check` reports no chapter 42 problem.
- **Still open, outside the chapter's files:** §1 construct rows (global schedule and registry; every 42 lesson keeps `constructs: []`, and split-check is green that way); §2 path hours (no action needed by the chapter); §3 I120/I164 register form; §4 the CURRICULUM respellings; §6 optional M44 placement and §9 optional M1 placement (global misconception data); §8 the rc-canary link (`.github/workflows/` still has no `rc-canary.yml`, so 42-04 keeps "is designed with one" and links nothing).

## 11. From the chapter 42 fixer, round 1 (2026-12-09)

- **CI for math items of core chapters.** `.github/workflows/proofs.yml` must also check item folders under `math/chapters/<NN>/exercises/` whose chapter has no `lessons/` in the math package (chapter 42's Stretch `42-04-ex3`; 45-05-ex2m), once the lookup of `open-42-engine-requests.md` §8 / `open-45-05-math-item-lookup.md` lands. The chapter does not edit `.github/`. Until then the lesson, README and HINTS say the item cannot be checked yet; the AUDIT-LOG box stays unticked.
- **I120's form.** The register lists I120 as `[S, G]` and CURRICULUM 42-03 says "generated", but the figure is hand-drawn and no generated import-graph view exists. **Request:** change I120's form to `[S]` in the curriculum (recorded as a deviation in AUDIT-LOG/42.md), or provide a generated `:::deps`-style import view for a small project, which the chapter would then add.
- **AUTHORING §12.8 approved wording for PFR.** The short form "formalized in about three weeks in late 2023 by about 30 contributors" has no primary source the chapter could find (project page, Tao's tour of 2023-11-18 and its comments). 42-05 now cites Tao's comment of 5 December 2023 ("the entire dependency graph is now green") and the tour's "less than a week since the project was launched", and gives no contributor count. **Request:** update §12.8's row, or add the primary source for the counts.
- **New local tags** in `chapter.json`: `clash-is-loop`, `rewrite-either-way` (42-02), `rfl-ignores-exports`, `importers-recheck-proofs`, `private-import-is-lint` (42-03), `rename-restates`, `deletion-names-replacement` (42-04). `broken-means-false` (42-01) is retired: no commit tests it.
- **New figures** (chapter-owned, registered in `figures/figures.json` and `chapter.json`): I4253 (bullets bind by position, 42-01), I4254 (what crosses a module boundary, 42-03), I4255 (the event-log blueprint, 42-05). I164's form is now `[S]` (it is hand-drawn).
- **Names proved in new demos, for the gate builders to avoid:** `three_charges_remaining` (`examples/ThreeChargesOnV1.lean`, `demos/RepeatHidesRename.lean`, 42-01-st), `counted_all` (`demos/InstanceSearchCost.lean`), `remaining_le_limit` (`demos/ClientInternals.lean`), `remaining_eq_by`, `remaining_eq_unfold` (`demos/ModuleExpose.lean`), `charges_after_reset_bound` (42-01-ex2), `two_charges_bound`, `two_charges_bound_v1`, `two_charges_bound_v2`, `three_charges_bound` (renamed from `refund_bound`, `refund_bound_v1/v2`, `refund_bound_three`).
- **Construct rows (unchanged).** 42-01 now quotes `local instance` and `section` from `demos/InstanceSearchCost.lean`, and `import Lean` with `#eval` of option defaults from `demos/HeartbeatUnit.lean` (reading only; no graded region writes them). Add them to §1's reading-only proposals if the registry wants them.

## 12. From the chapter 42 fixer, round 2 (2026-12-09)

- **Accepted variants of exercises in CI.** `scripts/ci/gate-attacks.mjs` discovers `accepts/` for gates, checkpoints and capstones, but only `cheats/` under `solutions/chapters/<ch>/exercises/<item>/` (its exercise loop passes `['cheats']`). The chapter now has `solutions/chapters/42-proof-engineering/exercises/03-ex1-only-the-public-api/accepts/A1/`, the evidence for 42-03's claim that a plain file still unfolds a `module` file's public, unexposed definitions (verified by the fixer on a scratch copy: "goal met: pass … passes against every library variant"). **Request:** include `accepts` in the exercise loop (`['cheats', 'accepts']`), so CI fails if a later Lean changes that behaviour.
- **I120's form: chapter applied.** `figures/figures.json` now registers I120 as `["S"]` (§11 asked the integrator; the register row is chapter-owned, so the chapter changed it). CURRICULUM 42-03's "(I120, generated)" stays a deviation until an import-graph view exists (`open-42-engine-requests.md` §13 (d)).
- **The chapter's Stretch is now a core item.** `42-04-ex3` ("Not a drop-in", core package, `libs = ["QuotaLib.v2", "QuotaLib.v3"]`) replaces the math-package item as the chapter's one Stretch (AUTHORING §7.10); CURRICULUM 42 says "Math-lens Stretch: bump a small Mathlib-using file". The math item is renamed `42-04-ex4m` (folder `04-ex4m-bump-the-mathlib-file`), an optional math-lens extra, ungraded until `open-42-engine-requests.md` §8 lands. **Request:** update CURRICULUM 42's exercise line, and keep §11's request for CI coverage of math items of core chapters (it now concerns `42-04-ex4m`).
- **Names proved in new demos, for the gate builders to avoid:** `fits_v1`, `stays_within_v1` (`demos/ReorderedOnV2.lean`, the Stretch's teammate proofs), `Counted.step` (`demos/InstanceSearchCost.lean`), `tri_60` (`demos/WhereTheWorkWent.lean`), `remaining_eq` in `demos/QuotaApi.lean`.
- **Local tag removed:** `repeat-all-goals` (no commit used it).

## Integrator resolution (Mastery fixes, 2026-12-09)

- **§1 landed:** 42-01 `diagnostics`, `profiler`, `maxHeartbeats` (not counted); 42-03 `module`, `public`, `public section`, `public import`, `import all`, `attr-expose` (reading only) and `lake test`, `lake lint`, `lake shake`; 42-04 `attr-deprecated`, `lake update`; `attr-irreducible` is 41-04's. Registry entries added; the lists are in `chapter.json` and front matter.
- **§2 decided:** the `requires` entries stay (42 adds 11-06 to the math-express variant); hours are generated.
- **§4 applied:** CURRICULUM writes `#count_heartbeats in`, and 42-03's module system as current on the pin.
- **§10, §11:** I120's form is the chapter's (`["S"]`); CURRICULUM 42-03 now says "a hand-drawn S figure until a generated import view exists". AUTHORING §12.8's PFR row is rewritten to the sources 42-05 cites (no contributor count). Optional M44 and M1 placements not added. `.github/workflows/proofs.yml` (job `math`) now checks the references of `math/chapters/<NN>/` folders that have exercises and no lessons (the math-lens items of 40 to 45).
- **§12 applied:** `gate-attacks.mjs` runs an exercise's `accepts/` (42: 24 attacks, 3 accepted variants, 0 failed); CURRICULUM 42's exercise line names the core Stretch `42-04-ex3` and the optional math extra `42-04-ex4m`.
