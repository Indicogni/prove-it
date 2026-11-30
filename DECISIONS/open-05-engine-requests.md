<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-05 Engine requests from the chapter 05 lead

Status: open question (engine owner: CLI and GRADE builders). Recorded 2026-11-29 by the chapter 05 lead while planning the reference chapter. Each item names the evidence, the workaround chapter 05 uses now, and what would let it drop the workaround. Nothing here blocks the chapter.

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

## 2. Tactic Predictor data (`./prove dev labs`)

**Evidence.** `./prove dev labs` prints "not implemented yet: Prove.cmdDevLabs". The site build fails on a `:::lab tactic-predictor` whose `generated/labs/tactic-predictor/<model>.json` is missing (`site/build.mjs`, "no lab data").

**Workaround.** Lesson 05-03 does not embed the Tactic Predictor. It settles the same prediction with generated data from `demos/NotGoalMoves.lean`: five first moves on one goal, each in its own theorem; the states at anchors `t1` and `t2` and the errors in `generated/out/05-connectives/demos/NotGoalMoves.txt` are Lean's real outcomes.

**Request.** When `dev labs` lands, chapter 05 adds `:::lab tactic-predictor` to 05-03's LAB with this model: file `chapters/05-connectives/demos/NotGoalMoves.lean`, declaration `try_intro`, the goal before line 17 (the goal `¬editor` with `editRule` and `hNoEdit` in context), candidates `intro hEditor`, `exfalso`, `exact hNoEdit`, `contradiction`, `apply hNoEdit`, `assumption`. The model file format is the engine owner's to define.

## 3. Per-theorem axiom allow-lists, for Gate 05

**Evidence.** CURRICULUM.md asks Gate 05 to prove three de Morgan laws with constructive axioms and the fourth with standard axioms. `check.toml` has one `axioms` value per item.

**Workaround (spiked on a scratch copy of the course, passes and fails as intended).** The gate sets `axioms = "standard"`, and its hidden fragment pins `#print axioms` for each constructive law under `#guard_msgs` (expected text: "'DeMorgan.<name>' does not depend on any axioms"). A learner who proves a constructive law with `by_cases` on an arbitrary proposition fails "hidden-checks", with the theorem named in the message.

**Request.** Either an `axioms_by_name` key (`{ not_or_split = "constructive", … }`), or two improvements to the hidden-check report: honour a `-- @lesson NN-LL` tag placed before a `#guard_msgs` command (today the failure prints no remediation lesson), and do not append the advice "keep each statement and its binders as given" to a `#guard_msgs` mismatch, which misleads here.

## 4. Review and AI items ship content inside GAP regions

**Evidence.** A review must ship the teammate's flawed proof, and AI items ship the assistant's proof, with `expect` naming the real failure (§7.11, §7.12). The only place a learner may edit is a GAP region, so the shipped proof sits inside one, with a `-- GAP` marker on one of its lines so the item counts as "starter state" until the learner deletes it. Spiked on a scratch copy: `./prove check 05-review` on such a starter prints "starter state: as shipped, as expected (unsolved)", and `--reference` on the fixed solution passes. But `./prove dev gen --check` reports "the starter differs from the challenge rebuilt from its solution", because `Gap.reconstructChallenge` always rebuilds a region body as `sorry -- GAP`.

**Workaround.** Chapter 05's review and AI items use that shape (shipped proof inside the region, `-- GAP` on its last line) and accept the one `dev gen` problem line per item until the rule changes.

**Request.** For `review` and `ai` items, let the authoring lint accept a starter region that differs from the reconstructed one when it carries a `-- GAP` marker, or define a marker (for example `-- @shipped`) that tells `reconstructChallenge` to keep the starter's region body.

## 5. Round-1 fixer additions (2026-11-29)

Recorded by the chapter 05 fixer after the round-1 review. Each names the evidence and the workaround now in place.

### 5.1 The Truth Table cross-check does not run anywhere

**Evidence.** `site/tools/truth-table-lean.mjs` exists, but no workflow and no step of `scripts/ci/check-all.sh` runs it, so the claim "CI checks every verdict" was false. **Workaround.** `chapters/05-connectives/demos/TruthTableVerdicts.lean` holds one `decide` theorem per formula of the chapter's three models, checked by `./prove check` and `./prove dev facts`; the lessons cite that demo. **Request.** Run the cross-check in `labs.yml` and in `check-all.sh` (generate, then elaborate with the pinned `lean`), and fail when a model changes without the demo, or replace the demo with the generated file.

### 5.2 Per-name `hypotheses` settings

**Evidence.** `05-ai2` must keep the assistant's unused `writeRule` (the evidence) but would like the unused-hypothesis advice on the learner's own `suspended_never_writes_fixed`. `hypotheses = "off"` turns it off for the whole item, so `./prove check 05-ai2` prints no advice line. **Workaround.** The README points at Lean's unused-variable linter warning instead. **Request.** `hypotheses = { default = "all-used", off = ["suspended_never_writes", "session_hyps_clash"] }` or similar.

### 5.3 Course markers in copyable code

**Evidence.** Worked examples end lines with `-- @at s1 -- @safe`. Lessons render them verbatim in fences, and copy copies them. **Workaround.** 05-01 defines them at first use ("course labels; Lean ignores comments"). **Request.** The site renders the label as a SAFE or CHOICE badge beside the line and strips both markers from the copied text.

### 5.4 Wording of starter-state and demo verdicts

**Evidence.** `./prove check 05-01` on untouched starters prints a summary that counts them as met ("4 met, 0 not met"), and a demo that shows an error prints "goal met: error …". Both read as passes to a first-time learner. **Workaround.** 05-01 IN YOUR EDITOR explains both. **Request.** Summaries say "N in starter state, M passed, K not met"; demo lines say "as expected: error …".

### 5.5 A fact for an anchor's line number

**Evidence.** Lessons said "line 15, the `rcases` line" by hand (§9.7 forbids it). **Workaround.** Prose now names the line by its content. **Request.** `{{fact <key>#<anchor> line}}` for "put the cursor on line N" instructions.

### 5.6 Hand-copied output blocks in CONCEPTS and HINTS

**Evidence.** `CONCEPTS.md` is not rendered by the site, so it cannot use `{{output}}` or `:::expected`; it quotes six error messages in `text` fences. All six were checked by script on 2026-11-29 to be substrings of `generated/out/05-connectives/**`. **Request.** A lint: every `text` fence in `CONCEPTS.md` and `HINTS.md` that looks like Lean output must be a substring of a file under `generated/out/`, or the site renders CONCEPTS with substitutions.

### 5.7 Witness-of: tie a witness to its theorem

**Evidence.** Chapter 05 now writes every witness as an application of the theorem (`edit_of_role True False True (by decide) …`), so Lean does the substitution. Where the learner writes the witness (05-05-ex2, 05-05-ex2m), the locked type is the theorem's conclusion at the values, which `decide` can also prove without the theorem. **Request.** `witness_of = { locked_not_owner_witness = "locked_not_owner" }`: the grader checks that the witness's proof term applies the named theorem.

### 5.8 Blocking: `./prove dev gen --check` fails on the review and on 05-ai1

**Evidence.** Section 4 above: `review/NoDeleteWhenSuspended.lean` and `ai/1-needless-classical/NotEditorProof.lean` ship content inside a GAP region, and `dev gen --check` reports that the starter differs from the challenge rebuilt from the solution. CI therefore fails on the chapter (AUTHORING §16.2). **Escalation.** This blocks the chapter's definition of done, not only a convenience: the `@shipped` rule (or equivalent) is needed before release. Recorded as a blocking item in `AUDIT-LOG/05.md`.

### 5.9 Blocking: Tactic Predictor data and `./prove dev labs`

**Evidence.** `./prove dev labs` is not implemented (section 2), so the Tactic Predictor that §16.1 lists for chapter 05 is absent, and `./prove dev labs --check` cannot run. **Escalation.** Listed as a blocking item in `AUDIT-LOG/05.md`.

## 6. Round-2 fixer additions (2026-11-30)

Recorded by the chapter 05 fixer after the round-2 review.

### 6.1 Blocking, narrowed: only the review still ships content inside a GAP

**Evidence.** `./prove dev gen --check` on 2026-11-30 prints one problem line, for `review/NoDeleteWhenSuspended.lean` ("the starter differs from the challenge rebuilt from its solution"). `05-ai1` no longer ships content inside a GAP: the assistant's `not_editor_of_not_edit` now sits outside the GAP regions (the overlay rule locks its text), and the learner proves `not_editor_of_not_edit_constructive`, the same statement, in a GAP whose body is `sorry -- GAP`, under `axioms = "constructive"`. The assistant's theorem is not in `locked`, so its `Classical.choice` is evidence (`./prove axioms`), not a failure. The review cannot follow that pattern: AUTHORING §7.11 needs the teammate's flawed proof shipped in the region the learner edits, and no text outside a GAP can hold it. The chapter does not place a `:= by` line or any other device to make the region rebuild; that would game the lint. **Escalation (engine owner, blocking §16.2).** The `-- @shipped` region rule of section 4: a marker on the region's opening line that tells `Gap.reconstructChallenge` to keep the starter's body for `review` and `ai` items. Until it lands, chapter 05 does not meet its definition of done (`AUDIT-LOG/05.md`).

### 6.2 `witness_applies`: a witness must apply its theorem

**Evidence.** Section 5.7 asked for `witness_of`. Round 2 confirmed the gap: a witness whose type is a closed truth (`¬False`, `2 ∣ 6`) passes the witness check with a bare `decide`, without touching the theorem. Chapter 05 now enforces the application through the overlay rule instead: the `apply <theorem> <values>` line is outside the GAPs, and each remaining hypothesis is its own GAP under a `·` bullet (`05-05-ex2`, `05-05-ex2m`; the GAP scanner accepts regions under bullets, and `check`, `--reference` and `dev gen --check` pass). That works only while the course supplies the head. **Request.** `witness_applies = { locked_not_owner_witness = "locked_not_owner" }` (or `witness_of`, as in 5.7): the grader checks that the head constant of the witness's proof term, after unfolding `by` blocks and `id`, is the named theorem, so later chapters can let learners write the application themselves.

### 6.3 Echo Lean warnings for AI items

**Evidence.** `./prove check 05-ai2` prints "elaborated: no errors", the starter line and the raw-log path; Lean's unused-variable warning on `writeRule` (the evidence the item is built around) appears only in the editor and in `.prove-out/05-ai2.log`. **What chapter 05 did.** The README and hint 2 send the learner to the editor and to the raw log by name. **Request.** For `ai` items (and reviews), print Lean's warnings, or at least linter warnings, under the "elaborated" line.

### 6.4 The Truth Table cross-check: `labs.yml` does not exist

**Evidence.** The header of `site/tools/truth-table-lean.mjs` says CI's `labs.yml` runs it, but `.github/workflows/` holds `integrity.yml`, `proofs.yml` and `site.yml` only, and no workflow or script calls the tool. Run by hand on 2026-11-30: `node site/tools/truth-table-lean.mjs` prints 21 `example`s, all elaborate with the pinned `lean`, and their statements equal, one for one, the 21 theorems of `chapters/05-connectives/demos/TruthTableVerdicts.lean`. **What chapter 05 did.** The lab captions no longer name the demo ("each verdict is re-checked in Lean by decide on Booleans", which both the demo and the tool do); the demo's docstring says it must change with the models and that the generated file is authoritative once CI runs it. **Request (unchanged from 5.1).** Add the job, then delete the demo.

### 6.5 `show_term` output cannot be pinned with `#guard_msgs`

**Evidence.** On the pin, `show_term trivial` prints its "Try this: … exact ⟨True.intro, True.intro⟩" suggestion when the file is run with `lake env lean`, but `#guard_msgs` does not capture it: both `lake env lean` and `./prove check` report that the docstring does not match an empty message list. This is Lean's behaviour, not the engine's. **What chapter 05 did.** `demos/TrivialOrder.lean` pins `#print` of each theorem instead, which shows the same proof term (`of_decide_eq_true …` on `1 = 1`, `⟨True.intro, True.intro⟩` on `True ∧ True`). **Request.** None; recorded so that later chapters do not try `show_term` under `#guard_msgs`.
