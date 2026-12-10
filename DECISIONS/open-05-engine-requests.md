<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Engine requests from the chapter 05 lead

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); resolved 2026-11-30: the engine requests by the engine owner (each has a **Resolved** line), the site items (§5.3, the site half of §5.5, a site copy of the §5.6 lint) by the site owner (below). Recorded 2026-11-29 by the chapter 05 lead while planning the reference chapter. Each item names the evidence, the workaround chapter 05 uses now, and what would let it drop the workaround. What chapter 05 still has to apply is listed in "Chapter follow-ups" at the end.

## 1. Message kinds for three errors the chapter shows

**Evidence.** `generated/lean-kinds.json` has no kind for these messages, so a demo cannot declare `expect = "error <kind>"` for them (`./prove check` says "`error` needs a message kind"), and they cannot feed `:::read-the-error`:

| Message starts with | Demo | Proposed kind |
|---|---|---|
| ``Invalid `⟨...⟩` notation`` | `chapters/05-connectives/demos/OrLikeAnd.lean` | `anonymous-constructor` |
| `Function expected` | `chapters/05-connectives/demos/IffApplied.lean` | `function-expected` |
| ``Tactic `rcases` failed`` | `chapters/05-connectives/demos/AndPatternOnOr.lean` | `rcases-failed` |
| ``Tactic `apply` failed`` | `chapters/05-connectives/demos/NotGoalMoves.lean` (third error) | `apply-failed` |

**Workaround.** The first three pin their message with `#guard_msgs` and declare `expect = "sorry <decl>"` (Lean's error recovery leaves a synthetic `sorry`); lessons quote the pinned block verbatim in a `lean` fence. The fourth appears in `generated/out/` as a later error of a file whose first error has a known kind. Every `:::read-the-error` in chapter 05 uses a known kind (`type-mismatch`, `app-type-mismatch`, `contradiction-failed`, `decide-failed`, `unsolved-goals`).

**Request.** Add the four probes to `tools/registry/core/Kinds.lean`. Chapter 05 then switches `OrLikeAnd` and `IffApplied` to error demos (no `#guard_msgs`) and may use them in `:::read-the-error`.

**Resolved (2026-11-30).** `tools/registry/core/Kinds.lean` has the four probes; `./prove dev facts` wrote `anonymous-constructor` (prefix ``Invalid `⟨...⟩` notation``), `function-expected` (`Function expected`), `rcases-failed` (``Tactic `rcases` failed``) and `apply-failed` (``Tactic `apply` failed``) into `generated/lean-kinds.json` (all four messages are untagged on the pin, so each is a prefix rule). Selftest row `variants/137-kind-rcases-failed` checks a demo that declares `expect = "error rcases-failed"`.

## 2. Tactic Predictor data (`./prove dev labs`)

**Evidence.** `./prove dev labs` prints "not implemented yet: Prove.cmdDevLabs". The site build fails on a `:::lab tactic-predictor` whose `generated/labs/tactic-predictor/<model>.json` is missing (`site/build.mjs`, "no lab data").

**Workaround.** Lesson 05-03 does not embed the Tactic Predictor. It settles the same prediction with generated data from `demos/NotGoalMoves.lean`: five first moves on one goal, each in its own theorem; the states at anchors `t1` and `t2` and the errors in `generated/out/05-connectives/demos/NotGoalMoves.txt` are Lean's real outcomes.

**Request.** When `dev labs` lands, chapter 05 adds `:::lab tactic-predictor` to 05-03's LAB with this model: file `chapters/05-connectives/demos/NotGoalMoves.lean`, declaration `try_intro`, the goal before line 17 (the goal `¬editor` with `editRule` and `hNoEdit` in context), candidates `intro hEditor`, `exfalso`, `exact hNoEdit`, `contradiction`, `apply hNoEdit`, `assumption`. The model file format is the engine owner's to define.

**Resolved (2026-11-30).** `./prove dev labs [--check] [<key>…]` (`tools/Prove/Dev/Labs.lean`, `tools/Worker/Predict.lean`). Model format: `labs/models/tactic-predictor/<key>.json` = `{ "v": 1, "anchors": [ { "anchor": "t1", "prompt": "…", "candidates": ["…", …] } ] }`, where `<key>` is the course file's key (`chapters/<key>.lean`) and each anchor is an `-- @at` anchor of that file. The worker runs every candidate where the file's own step at the anchor starts (the step's `ContextInfo` and goals, error recovery off), so each outcome is Lean's: `progress`, `closed`, `error` (with Lean's message) or `no-change`. The data goes to `generated/labs/tactic-predictor/<key>.json` in the shape `site/lib/labdata.mjs` checks (verified: no problems). The model for this request is committed as `labs/models/tactic-predictor/05-connectives/demos/NotGoalMoves.json` (anchor `t1`, which is `intro hEditor` in `try_intro`, now line 14) with the six candidates, and its data is generated: `intro hEditor` progress, `exfalso` progress, `exact hNoEdit` error (the same "Type mismatch" text as `generated/out/05-connectives/demos/NotGoalMoves.txt`), `contradiction`, `apply hNoEdit` and `assumption` error. Chapter 05 can now add `:::lab tactic-predictor model=05-connectives/demos/NotGoalMoves` to 05-03's LAB. `scripts/ci/check-all.sh` runs `./prove dev labs --check`; selftest row `variants/127-dev-labs-predictor`.

## 3. Per-theorem axiom allow-lists, for Gate 05

**Evidence.** CURRICULUM.md asks Gate 05 to prove three de Morgan laws with constructive axioms and the fourth with standard axioms. `check.toml` has one `axioms` value per item.

**Workaround (spiked on a scratch copy of the course, passes and fails as intended).** The gate sets `axioms = "standard"`, and its hidden fragment pins `#print axioms` for each constructive law under `#guard_msgs` (expected text: "'DeMorgan.<name>' does not depend on any axioms"). A learner who proves a constructive law with `by_cases` on an arbitrary proposition fails "hidden-checks", with the theorem named in the message.

**Request.** Either an `axioms_by_name` key (`{ not_or_split = "constructive", … }`), or two improvements to the hidden-check report: honour a `-- @lesson NN-LL` tag placed before a `#guard_msgs` command (today the failure prints no remediation lesson), and do not append the advice "keep each statement and its binders as given" to a `#guard_msgs` mismatch, which misleads here.

**Resolved (2026-11-30), both.** (1) `check.toml` key `axioms_by_name = { not_or_split = "constructive", not_or_join = "constructive", … }`: each named theorem (it must be in `locked` or `kills`; `dev gen` reports another name) is held to its own allow-list, the others to `axioms`. Check 9, the verdict, `./prove axioms` and the "allowed: …" text all use it (`CheckConfig.allowedAxiomsFor`, `Grade.allowedFor`). Gate 05 can set `axioms = "standard"` with the four constructive laws named, and drop the `#print axioms` pins. (2) A `-- @lesson NN-LL` tag before a command that is not a declaration (a `#guard_msgs` pin, a `#guard`) now covers the lines up to the next blank line (`Prove.fragmentLessonSpans`, `GradeRequest.lessonSpans`), and a `#guard_msgs` failure reads "Lean printed `'DeMorgan.not_or_split' depends on axioms: [propext, Classical.choice, Quot.sound]` where the course expects `'DeMorgan.not_or_split' does not depend on any axioms`" with "revisit 05-06" and without the statement advice. Selftest rows `variants/112-…`, `113-axioms-by-name-classical`, `120-twin-guard-msgs-pin`.

## 4. Review and AI items ship content inside GAP regions

**Evidence.** A review must ship the teammate's flawed proof, and AI items ship the assistant's proof, with `expect` naming the real failure (§7.11, §7.12). The only place a learner may edit is a GAP region, so the shipped proof sits inside one, with a `-- GAP` marker on one of its lines so the item counts as "starter state" until the learner deletes it. Spiked on a scratch copy: `./prove check 05-review` on such a starter prints "starter state: as shipped, as expected (unsolved)", and `--reference` on the fixed solution passes. But `./prove dev gen --check` reports "the starter differs from the challenge rebuilt from its solution", because `Gap.reconstructChallenge` always rebuilds a region body as `sorry -- GAP`.

**Workaround.** Chapter 05's review and AI items use that shape (shipped proof inside the region, `-- GAP` on its last line) and accept the one `dev gen` problem line per item until the rule changes.

**Request.** For `review` and `ai` items, let the authoring lint accept a starter region that differs from the reconstructed one when it carries a `-- GAP` marker, or define a marker (for example `-- @shipped`) that tells `reconstructChallenge` to keep the starter's region body.

**Resolved (2026-11-30): the `-- @shipped` marker.** A GAP region whose open marker line ends with ` -- @shipped` (in the starter and the solution alike, since the marker line is outside the region and the overlay rule compares it) ships content: `./prove dev gen --check` compares the starter with `Gap.expectedStarter`, which is the challenge rebuilt from the solution except that each shipped region keeps the starter's body. The lint also requires that the item is a review or an AI item and that the shipped body carries a `-- GAP` marker (so the item starts in its starter state). The challenge itself still gets `sorry -- GAP` in that region (only the statement matters there). For an item with `expect = "pass"` (a correct AI item), a clean file whose only markers are in shipped regions is the item as shipped: `./prove check` prints "starter state: the AI item as shipped; judge it before you change anything" instead of "GAP markers are left". Checked on a scratch copy of the course: with the marker on line 15 of both `review/NoDeleteWhenSuspended.lean` files, `dev gen --check` no longer reports the review, `./prove check 05-review` prints "starter state: as shipped, as expected (unsolved)", and `--reference` passes. Selftest rows `variants/121-…` to `126-shipped-outside-review`.

## 5. Round-1 fixer additions (2026-11-29)

Recorded by the chapter 05 fixer after the round-1 review. Each names the evidence and the workaround now in place.

### 5.1 The Truth Table cross-check does not run anywhere

**Evidence.** `site/tools/truth-table-lean.mjs` exists, but no workflow and no step of `scripts/ci/check-all.sh` runs it, so the claim "CI checks every verdict" was false. **Workaround.** `chapters/05-connectives/demos/TruthTableVerdicts.lean` holds one `decide` theorem per formula of the chapter's three models, checked by `./prove check` and `./prove dev facts`; the lessons cite that demo. **Request.** Run the cross-check in `labs.yml` and in `check-all.sh` (generate, then elaborate with the pinned `lean`), and fail when a model changes without the demo, or replace the demo with the generated file.

**Resolved (2026-11-30) for `check-all.sh`.** `scripts/ci/truth-table-check.sh` generates the file with `site/tools/truth-table-lean.mjs` and elaborates it with `lake env lean` (the pinned toolchain); a model problem or a verdict Lean does not confirm fails it ("21 verdicts checked by decide on the pinned Lean" today). `scripts/ci/check-all.sh` runs it as a step. The generated file is now the authoritative check, so the demo can go when the chapter wants. `.github/workflows/` is not the engine owner's: whoever owns the workflows adds one step `scripts/ci/truth-table-check.sh` (to `site.yml`, or a new `labs.yml`).

### 5.2 Per-name `hypotheses` settings

**Evidence.** `05-ai2` must keep the assistant's unused `writeRule` (the evidence) but would like the unused-hypothesis advice on the learner's own `suspended_never_writes_fixed`. `hypotheses = "off"` turns it off for the whole item, so `./prove check 05-ai2` prints no advice line. **Workaround.** The README points at Lean's unused-variable linter warning instead. **Request.** `hypotheses = { default = "all-used", off = ["suspended_never_writes", "session_hyps_clash"] }` or similar.

**Resolved (2026-11-30).** `hypotheses = { off = ["suspended_never_writes", "session_hyps_clash"], reason = "…" }` (`default = "all-used"` may be written and is the only default; `reason` is required, as in the string form). Check 13 skips the named locked theorems and checks the others, for learners (advice) and references (a gate); the pass line says "every hypothesis used (except in `…`, which keep one unused on purpose)". Selftest rows `variants/112-…`, `115-hypotheses-off-by-name`.

### 5.3 Course markers in copyable code

**Evidence.** Worked examples end lines with `-- @at s1 -- @safe`. Lessons render them verbatim in fences, and copy copies them. **Workaround.** 05-01 defines them at first use ("course labels; Lean ignores comments"). **Request.** The site renders the label as a SAFE or CHOICE badge beside the line and strips both markers from the copied text.

### 5.4 Wording of starter-state and demo verdicts

**Evidence.** `./prove check 05-01` on untouched starters prints a summary that counts them as met ("4 met, 0 not met"), and a demo that shows an error prints "goal met: error …". Both read as passes to a first-time learner. **Workaround.** 05-01 IN YOUR EDITOR explains both. **Request.** Summaries say "N in starter state, M passed, K not met"; demo lines say "as expected: error …".

**Resolved (2026-11-30).** A run of several files ends "4 in starter state, 0 passed, 0 not met" (with ", J as expected" when demos are in it), and a demo or example whose outcome is not `pass` prints "as expected: error type-mismatch". `generated/out/05-connectives/demos/*.txt` were regenerated (`./prove dev facts --only 05`; only the verdict line of the 20 error demos changed). The 05-01 IN YOUR EDITOR text that explains the old wording, and any audit note that quotes "N met", should follow. Selftest rows `variants/71-…`, `135-demo-every-message`.

### 5.5 A fact for an anchor's line number

**Evidence.** Lessons said "line 15, the `rcases` line" by hand (§9.7 forbids it). **Workaround.** Prose now names the line by its content. **Request.** `{{fact <key>#<anchor> line}}` for "put the cursor on line N" instructions.

**Resolved on the engine side (2026-11-30).** Every `<key>#<anchor>` fact now carries `line` (the anchored step's or `#eval`'s line); `generated/facts/05.json` was regenerated (`"05-connectives/examples/VacuousTruth#s3": {"line": 23, "goals_after": 2, "cases": 2}`). The site's `FACT_FIELDS` list (`site/build.mjs`) must add `line` before `{{fact … line}}` builds (site owner).

### 5.6 Hand-copied output blocks in CONCEPTS and HINTS

**Evidence.** `CONCEPTS.md` is not rendered by the site, so it cannot use `{{output}}` or `:::expected`; it quotes six error messages in `text` fences. All six were checked by script on 2026-11-29 to be substrings of `generated/out/05-connectives/**`. **Request.** A lint: every `text` fence in `CONCEPTS.md` and `HINTS.md` that looks like Lean output must be a substring of a file under `generated/out/`, or the site renders CONCEPTS with substitutions.

**Resolved (2026-11-30).** `./prove dev gen [--check]` lints every ```` ```text ```` fence of each chapter's `CONCEPTS.md` and `HINTS.md` that quotes Lean output (a line with `error:`, `warning:`, `info:` or a `⊢` goal): it must be a substring of one file under `generated/out/<chapter>/`. Chapter 05's six fences pass; changing one character of one of them on a scratch copy gave "CONCEPTS.md:65: this text block quotes Lean output that is in no file under generated/out/05-connectives/".

### 5.7 Witness-of: tie a witness to its theorem

**Evidence.** Chapter 05 now writes every witness as an application of the theorem (`edit_of_role True False True (by decide) …`), so Lean does the substitution. Where the learner writes the witness (05-05-ex2, 05-05-ex2m), the locked type is the theorem's conclusion at the values, which `decide` can also prove without the theorem. **Request.** `witness_of = { locked_not_owner_witness = "locked_not_owner" }`: the grader checks that the witness's proof term applies the named theorem.

**Resolved (2026-11-30)** as `witness_applies` (see §6.2).

### 5.8 Blocking: `./prove dev gen --check` fails on the review and on 05-ai1

**Evidence.** Section 4 above: `review/NoDeleteWhenSuspended.lean` and `ai/1-needless-classical/NotEditorProof.lean` ship content inside a GAP region, and `dev gen --check` reports that the starter differs from the challenge rebuilt from the solution. CI therefore fails on the chapter (AUTHORING §16.2). **Escalation.** This blocks the chapter's definition of done, not only a convenience: the `@shipped` rule (or equivalent) is needed before release. Recorded as a blocking item in `AUDIT-LOG/05.md`.

**Resolved on the engine side (2026-11-30)**: the `-- @shipped` rule of §4. The chapter applies it (see "Chapter follow-ups").

### 5.9 Blocking: Tactic Predictor data and `./prove dev labs`

**Evidence.** `./prove dev labs` is not implemented (section 2), so the Tactic Predictor that §16.1 lists for chapter 05 is absent, and `./prove dev labs --check` cannot run. **Escalation.** Listed as a blocking item in `AUDIT-LOG/05.md`.

**Resolved (2026-11-30)**: `./prove dev labs` and its data for the 05-03 model (§2).

## 6. Round-2 fixer additions (2026-11-30)

Recorded by the chapter 05 fixer after the round-2 review.

### 6.1 Blocking, narrowed: only the review still ships content inside a GAP

**Evidence.** `./prove dev gen --check` on 2026-11-30 prints one problem line, for `review/NoDeleteWhenSuspended.lean` ("the starter differs from the challenge rebuilt from its solution"). `05-ai1` no longer ships content inside a GAP: the assistant's `not_editor_of_not_edit` now sits outside the GAP regions (the overlay rule locks its text), and the learner proves `not_editor_of_not_edit_constructive`, the same statement, in a GAP whose body is `sorry -- GAP`, under `axioms = "constructive"`. The assistant's theorem is not in `locked`, so its `Classical.choice` is evidence (`./prove axioms`), not a failure. The review cannot follow that pattern: AUTHORING §7.11 needs the teammate's flawed proof shipped in the region the learner edits, and no text outside a GAP can hold it. The chapter does not place a `:= by` line or any other device to make the region rebuild; that would game the lint. **Escalation (engine owner, blocking §16.2).** The `-- @shipped` region rule of section 4: a marker on the region's opening line that tells `Gap.reconstructChallenge` to keep the starter's body for `review` and `ai` items. Until it lands, chapter 05 does not meet its definition of done (`AUDIT-LOG/05.md`).

**Resolved (2026-11-30)**: the rule of §4 is in the engine; the review needs only the marker (see "Chapter follow-ups").

### 6.2 `witness_applies`: a witness must apply its theorem

**Evidence.** Section 5.7 asked for `witness_of`. Round 2 confirmed the gap: a witness whose type is a closed truth (`¬False`, `2 ∣ 6`) passes the witness check with a bare `decide`, without touching the theorem. Chapter 05 now enforces the application through the overlay rule instead: the `apply <theorem> <values>` line is outside the GAPs, and each remaining hypothesis is its own GAP under a `·` bullet (`05-05-ex2`, `05-05-ex2m`; the GAP scanner accepts regions under bullets, and `check`, `--reference` and `dev gen --check` pass). That works only while the course supplies the head. **Request.** `witness_applies = { locked_not_owner_witness = "locked_not_owner" }` (or `witness_of`, as in 5.7): the grader checks that the head constant of the witness's proof term, after unfolding `by` blocks and `id`, is the named theorem, so later chapters can let learners write the application themselves.

**Resolved (2026-11-30).** `check.toml` key `witness_applies = { <witness> = "<locked theorem>" }` (the witness must be in `witness`, the theorem in `locked`; `dev gen` reports otherwise). Check 14 reads the witness's proof term in the clean process and requires its head constant, after metadata, leading `fun` binders, `let`/`have`, `id` and beta-redexes are unfolded (`Grade.proofHead?`), to be the named theorem; a bare `⟨fun h => h, fun h => h⟩` fails with "the witness `split_witness` must apply `not_or_split` to values and to proofs of its hypotheses … (it is built from `And.intro`)". Selftest rows `variants/112-…`, `114-witness-applies-bare-term`.

### 6.3 Echo Lean warnings for AI items

**Evidence.** `./prove check 05-ai2` prints "elaborated: no errors", the starter line and the raw-log path; Lean's unused-variable warning on `writeRule` (the evidence the item is built around) appears only in the editor and in `.prove-out/05-ai2.log`. **What chapter 05 did.** The README and hint 2 send the learner to the editor and to the raw log by name. **Request.** For `ai` items (and reviews), print Lean's warnings, or at least linter warnings, under the "elaborated" line.

**Resolved (2026-11-30)** for every item and file: `./prove check` now prints every learner error and warning in full under the "elaborated:" line, as `generated/out/` does (`open-05-integration.md` §2). `./prove check 05-ai2` shows Lean's "Variable name `writeRule` is not explicitly referenced" warning; with the `hypotheses` table (§5.2) it can also give the advice on the learner's own theorem.

### 6.4 The Truth Table cross-check: `labs.yml` does not exist

**Evidence.** The header of `site/tools/truth-table-lean.mjs` says CI's `labs.yml` runs it, but `.github/workflows/` holds `integrity.yml`, `proofs.yml` and `site.yml` only, and no workflow or script calls the tool. Run by hand on 2026-11-30: `node site/tools/truth-table-lean.mjs` prints 21 `example`s, all elaborate with the pinned `lean`, and their statements equal, one for one, the 21 theorems of `chapters/05-connectives/demos/TruthTableVerdicts.lean`. **What chapter 05 did.** The lab captions no longer name the demo ("each verdict is re-checked in Lean by decide on Booleans", which both the demo and the tool do); the demo's docstring says it must change with the models and that the generated file is authoritative once CI runs it. **Request (unchanged from 5.1).** Add the job, then delete the demo.

**Resolved for `check-all.sh` (2026-11-30)**: see §5.1; the workflow step is for the owner of `.github/workflows/`.

### 6.5 `show_term` output cannot be pinned with `#guard_msgs`

**Evidence.** On the pin, `show_term trivial` prints its "Try this: … exact ⟨True.intro, True.intro⟩" suggestion when the file is run with `lake env lean`, but `#guard_msgs` does not capture it: both `lake env lean` and `./prove check` report that the docstring does not match an empty message list. This is Lean's behaviour, not the engine's. **What chapter 05 did.** `demos/TrivialOrder.lean` pins `#print` of each theorem instead, which shows the same proof term (`of_decide_eq_true …` on `1 = 1`, `⟨True.intro, True.intro⟩` on `True ∧ True`). **Request.** None; recorded so that later chapters do not try `show_term` under `#guard_msgs`.

## Chapter follow-ups (engine owner, 2026-11-30)

The engine now supports what the sections above asked for; these chapter-side edits use it (the engine owner does not edit chapter files):

1. **Blocking §16.2 item.** Append ` -- @shipped` to the GAP open line (line 15) of both `chapters/05-connectives/review/NoDeleteWhenSuspended.lean` and `solutions/chapters/05-connectives/review/NoDeleteWhenSuspended.lean`. Then `./prove dev gen --check` reports nothing for the chapter (verified on a scratch copy).
2. Gate 05 (and the twin) may replace the `#print axioms` pins by `axioms_by_name` (§3); if the pins stay, their failures now carry "revisit 05-06".
3. `05-ai2` may use `hypotheses = { off = ["suspended_never_writes", "session_hyps_clash"], reason = "…" }` (§5.2) and restore the advice on `suspended_never_writes_fixed`.
4. `05-05-ex2` and `05-05-ex2m` may add `witness_applies` (§6.2).
5. 05-03 LAB may embed `:::lab tactic-predictor model=05-connectives/demos/NotGoalMoves` (§2; the data is in `generated/labs/`).
6. 05-01 IN YOUR EDITOR: the summary and demo wording changed (§5.4).
7. The gate twin may drop `set_option genCtorIdx false in` (`open-05-gate-ctoridx.md`).

## Site items (site owner, 2026-11-30)

- §5.3, course markers in copyable code: resolved. Labels render as SAFE/CHOICE badges beside the line and never reach displayed, copied or linked code (`open-05-lab-source-docstrings.md`).
- §5.5, the site half: `line` is a fact field, so `{{fact <key>#<anchor> line}}` builds.
- §5.6, hand-copied output in CONCEPTS and HINTS: the engine's `dev gen` lint (above) is the authority; the site build runs the same rule, so a page build fails early too. The site build fails a `text` fence in a chapter's `CONCEPTS.md` or `HINTS.md` that looks like Lean output (an `error:`/`warning:` header, "unsolved goals", "Type mismatch", an axiom line or `⊢`) unless it is a verbatim part of a file under `generated/out/` (`lintCopiedOutput` in `site/lib/lint.mjs`). Chapter 05's six fences pass.
- §5.1 and §6.4, the Truth Table cross-check: not a site change. The tool's header no longer claims that CI runs it. A second cross-check, `site/tools/evaluation-stepper-lean.mjs --run`, is in the same position; both wait for a labs job (workflow owner).
- §2, Tactic Predictor data: `generated/labs/tactic-predictor/05-connectives/demos/NotGoalMoves.json`, written by `./prove dev labs`, passes the site's contract (`checkPredictor`) unchanged, and a scratch copy of 05-03 with `:::lab tactic-predictor model=05-connectives/demos/NotGoalMoves` builds with 0 errors (chapter follow-up 5).

## Chapter applied (chapter 05, 2026-11-30)

All seven chapter follow-ups are applied: (1) ` -- @shipped` on line 15 of both review files; (2) Gate 05 and the twin use `axioms_by_name` (the four constructive laws `constructive`) and their hidden `#print axioms` pins are removed; (3) `05-ai2` uses the `hypotheses` table; (4) `witness_applies` in `05-05-ex2` and `05-05-ex2m`; (5) 05-03's LAB is `:::lab tactic-predictor model=05-connectives/demos/NotGoalMoves` (front matter `lab: tactic-predictor`); (6) 05-01 IN YOUR EDITOR uses the new wording; (7) the twin drops `set_option genCtorIdx false in`. §1: `OrLikeAnd`, `IffApplied` and `AndPatternOnOr` are error demos (`anonymous-constructor`, `function-expected`, `rcases-failed`) with no `#guard_msgs`; 05-02 and 05-04 show their generated output with `{{output}}`. §5.1/§6.4: `demos/TruthTableVerdicts.lean` stays until a CI workflow runs `scripts/ci/truth-table-check.sh`; its docstring says so. Nothing is committed.

## Integrator resolution (2026-12-01)

- **§5.1, §6.4 (workflow step): resolved.** `.github/workflows/proofs.yml` runs `scripts/ci/truth-table-check.sh`, `scripts/ci/quantifier-game-check.sh` and `node site/tools/evaluation-stepper-lean.mjs --run` after the selftest (AUTHORING §11 places them in `labs.yml`, which does not exist yet; they move there with it). Chapter 05 may delete `demos/TruthTableVerdicts.lean` once it no longer cites it.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Every engine request has its 2026-11-30 resolution; §6.5 (`show_term`) is a chapter matter. No engine item open.
