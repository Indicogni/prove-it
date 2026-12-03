<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 0006 Owner rulings on the spine build's open questions

Status: binding ruling record. Recorded 2026-12-01 by the master decider, acting for the course owner, who delegated these choices. Source: the 26 owner-decision rows of `DECISIONS/triage-spine.md`.

Each ruling names its source, the decision, the reason, the text it changed and who acts on it. The guiding order: the learner's benefit first, then honest claims, then a coherent specification changed as little as possible. Every source file now carries an "Owner ruling" note that points here.

## Rulings

### 1. Time to the first proof state in chapter 00

Source: `open-00-pilot-time.md`, Request. **Accepted.**

The first human pilot (still recommended by `0000-owner-rulings.md`, row "pilot") measures two times per tester: to the evaluation in 00-01's LAB (the first install-free win) and to the first state in 00-02's Proof Theater (the first real proof state). The target is a median of 15 minutes for each. If the second is missed, chapter 00 shows the generated state `FirstProof@s1` as a `:::state` in 00-01's section "Tests sample, proofs cover", with a one-sentence plain reading of the hypotheses and the goal. Moving 00-02's LAB earlier is not chosen: §3.1 fixes the order of the beats, and the LAB already comes right after RECALL and COMMIT.

Why: the 31 minutes in the source file are authored estimates; §2.6 and §3.4 bind on measured time. The `:::state` costs one generated block and no restructuring.

Changed: AUTHORING §2.6, pilot targets, row "ST, CU".

### 2. Where the long form of the sentence sits in 00-04

Source: `open-00-requests.md` §8. **Ratified as built.**

The trunk carries the short form verbatim and a plain paraphrase of the long form; the `:::deeper` fold carries the long form verbatim and defines "kernel", "type" and "value".

Why: CURRICULUM also requires that the 00-04 trunk use no word the learner has not met, and the long form needs three such words. Defining them in the trunk would add load to a chapter whose path to the first proof state is already long (ruling 1). §2.2 still holds ("in 00-04"), and no later lesson requires the fold (§2.7): 03-02 ("A proof is a value") teaches the idea in its own trunk.

Changed: CURRICULUM §4.4, 00-04.

### 3. The construct cap in fast-lane lessons

Source: `open-01-construct-schedule-round2.md`, item 5. **Accepted, with a bound.**

A `lane: math-fast` lesson is exempt from the cap of six new constructs. Its `constructs` may list only items that the lessons it replaces introduce: 01-01 to 01-05 for 01-00, 02-01 to 02-04 for 02-00. The cap of four new tactics and the 45-minute cap on measured time still apply.

Why: §2.7 and §4.1 make 01-00 replace five lessons on math-express, and the concept closure rule (§3.7 rule 10) then needs 01-00 to introduce what those five lessons introduce. A cap of six cannot hold there. The subset bound keeps a lane lesson from introducing anything the full lessons do not.

Changed: AUTHORING §3.7 rule 1.

### 4. Reading a supplied definition before 01-03

Source: `open-01-integrator-requests.md` §2. **Ruled: `def` gets a reading-only introduction at 01-01.**

01-01 and 01-02 may show supplied one-line definitions with a one-sentence reading, as built. Learners write `def` from 01-03 on (01-00 on the fast lane). The mechanism is the reading-only introduction of ruling 7.

Why: a schedule row makes the allowance visible on the "Notation so far" card and checkable; an unwritten allowance would contradict §3.7 rule 5.

Changed: AUTHORING §3.7 rule 5 (names this case as an example).

### 5. A third commit in fast-lane lessons

Source: `open-01-integrator-requests.md` §9. **Accepted.**

A `lane: math-fast` lesson may have three `commit` blocks. 01-00 turns its "Write something before opening" placement question (what `#check (twice)` prints) into commit c, and M10 is placed in 01-00 with its callout after that reveal.

Why: §2.7 already tells a fast-lane learner who "misses two or more" of its COMMIT items to take chapters 01 and 02. With two items that rule means "misses both", and the third placement question sits in a fold that nothing records.

Changed: AUTHORING §3.1, the COMMIT row.

### 6. Gate 03 and prove-or-refute slots

Source: `open-03-integrator-requests.md` §6. **Accepted.**

Gate 03 and its twin switch their closed claims to `either` pairs: the claim, and its Bool form `decide (claim) = false`. Pair only claims built from `=`, `<`, `≤` or `∣` on numerals, which have the decision procedures the gate README already names, and make at least one paired claim true, so that the pairs do not give the answer away. Claims with variables have no Bool form before `¬` (05-03) and stay supplied true statements. The README may keep the prediction written before opening the file. If the gate keeps "term proofs" for its true claims, `term_only` can name them.

Why: the gate's skill is judging which claims are false, and today only the learner's own `NOTES.md` checks that judgement. `either` slots (check 18, selftest rows 140 to 147) have landed, and they read which slot is true only from the protected solution.

Changed: CURRICULUM §4.4, Gate 03; AUTHORING §7.8, "`either` slots" (the Bool form as the negation slot before 05-03).

### 7. Does a reading-only introduction count for the policy?

Source: `open-05-integrator-requests.md` §1, the row on `∧`, `→`, `¬`, `∀`, `∃`. **Ruled: no, not for writing.**

A reading-only introduction (the spoken-reading card at 00-03; `def` at 01-01 under ruling 4) lets course text show the construct from that lesson: examples, supplied statements, states and prose. It does not let a learner region or a reference solution write it. For those, the policy counts the first introduction that is not reading-only: `∧` at 03-02, `→` at 01-03 (01-00 on the fast lane), `¬` at 05-03, `∀` at 06-01, `∃` at 06-03.

Why: §3.7 rule 7 says exercises and gates must never depend on a construct that has not been introduced. Reading `¬` aloud on a card is not being taught what it means or how to prove it (05-03 does that). Counting the card lets check 12 accept `¬` in any learner line after 00-03, including before 05-03, and would let a reference solution depend on it unnoticed.

Evidence (2026-12-01, scratch copy `.prove-out/scratch/decider-0006/course` with the five 00-03 introductions removed from `generated/constructs.core.json`): `./prove check <folder> --reference` on chapters 00 to 12, CP1 and the Essentials capstone, and `./prove check --gate NN [--twin] --reference` for gates 03 to 12, print the same verdict and policy lines as on the real tree, so no current reference depends on a reading-only introduction. A probe line `have hn : ¬ False := fun h => h` in the reference of 04-01-ex1 is refused on the scratch copy ("`¬ False` (`not`) is not available yet at lesson 04-01: it is introduced in 05-03"); on the real registry `¬` passes and only `False` and `have` are refused.

Changed: AUTHORING §3.7 rule 5.

### 8. A statement-lock reveal in AI and review items

Source: `open-08-ai-statement-lock.md`, Request. **Accepted, as a narrow exception to §7.6.**

In an AI item revealed by `statement-lock`, or a review whose flaw is a changed statement, a proof region may start at the header of one locked theorem (shape 2 of the source file). The header is the same in starter and solution, and the region holds no other declaration.

Why: the learner must be able to paste the assistant's version, with its extra hypothesis, and watch the statement lock refuse it. With the header outside the region, the overlay rule refuses the paste before the statement lock runs, and `./prove ai-check --against` lands only before 26-05. Check 7 compares the elaborated statement with the challenge, so it is the real lock (the source file shows its message on `08-ai1`); for that one header the textual lock adds nothing.

Changed: AUTHORING §7.6, "Proof gaps enclose proof bodies only".

### 9. Splitting 09-04

Source: `open-09-04-split.md`, Proposal. **Not now.**

§3.4 stands: 09-04 is split when its measured median core time exceeds 45 minutes.

Why: the build's counts are within the limits (REASON 1,549 words of 1,600, core 2,303), and the build's counter is the definition §3.2 uses (core prose excludes code); length targets are lint warnings, not a split trigger. Chapter 09 already has six lessons, the §4.1 cap, so the proposed renumbering would give it seven, which §3.4 forbids unless a lesson moves to the front of chapter 10 or depth moves into `CONCEPTS.md`. The proposal's division of content is recorded as the preferred shape if a measurement triggers the split; the curriculum owner then also names the move that keeps the cap.

Changed: nothing.

### 10. `split` at 09-03

Source: `open-09-registry.md`, "Owner ruling needed". **Yes.**

`split` is introduced at 09-03 on every path that includes 09-03, beside 09-01 on the core paths. The Essentials capstone keeps its ban on `split` (option (a)'s `check.toml`), now stated as a capstone rule rather than a fact about the path.

Why: the Essentials path reaches 09-03 and Gate 09 without 09-01, yet every equation of a well-founded definition the chapter reasons about is an `if`, and `split` is the move made for that shape. The fallback (`by_cases`, then `rw [if_pos h]`) would teach two ways to take an `if` apart and register four more lemma names, with no gain for the learner. 09-03 then introduces one tactic (`termination_by` and `decreasing_by` are constructs), within the cap of four.

Changed: CURRICULUM §4.4, 09-03; CURRICULUM §4.12, the reason given for the capstone's ban.

### 11. The line between triage kinds (c) and (d)

Source: `open-11-curriculum-notes.md` §1. **Accepted.**

Kind (d) reads "true, needs a lemma (perhaps a more general one)". Generalizing what the proof carries from step to step belongs to (c), whose repair is to prove more (11-05).

Why: as written, "a lemma or a generalization" overlapped with (c), since M40's truth ("the hypothesis is too weak; generalize") is the repair for (c). Chapter 11's lessons, demos and figure I58 already use the new line.

Changed: CURRICULUM §4.4, 11-01.

### 12. The heartbeat-masking AI item

Source: `open-11-curriculum-notes.md` §4. **Accepted.**

The AI segment's scenario is a `simp` that unfolds a recursive function thousands of times, wrapped in `set_option maxHeartbeats 0` and a raised `maxRecDepth`.

Why: the old sentence was false on this pin. A `simp` that really loops stops at the recursion limit, and `set_option maxHeartbeats 0` does not change that (`chapters/11-stuck/demos/LoopLimits.lean`), so the scenario as written would not build.

Changed: CURRICULUM §4.4, chapter 11 AI segment.

### 13. The minimal working example on the Essentials path

Source: `open-11-mwe-essentials.md`, Request. **Ruled: the places CURRICULUM already names stand.**

Essentials learners get the MWE recipe from the reference page's "how to ask for help" card (§10.1), linked from 11-03's PRACTICE, and later from the drill rep of §4.13. No third card (§3.1 fixes two per lesson) and no new section in 11-03, whose REASON is about finding lemmas. Until the reference card exists, 11-03's PRACTICE keeps pointing to the section in `CONCEPTS.md`.

Why: CURRICULUM's 11-06 note already promises the reference card and the drill rep; neither exists yet, and the drills arrive in Phase 4, after Release 1. The reference card is the Release 1 route.

Changed: CURRICULUM §4.4, the 11-06 note.

### 14. The vacuity guard's "inlines a copy" probe

Source: `open-12-04-vocabulary.md` §3. **Ruled: a policy failure never counts as caught; pure-arithmetic implementations are exempt from that probe, and the README says so.**

When the implementation's body uses only the logical core of check 11, `./prove dev vacuity` reports the probe as not applicable, and the item README says that a statement which recomputes the function passes the grader and inherits the function's bugs.

Why: the probe asks whether the vocabulary check refuses a copy of the implementation. A tactic or construct policy failure answers a different question (what the learner may write at that lesson), so the same statement would count as caught in 12-04 and not later. For a body built from numerals and arithmetic, no vocabulary can refuse a copy, and rewriting the implementation with an `if` only moves the problem: `∀ n, f n = (n + 5) / 10 * 10` still passes 12-04-ex1. Saying so is more honest than a probe that looks caught.

Changed: AUTHORING §7.10, "Kills items".

### 15. CP1's states task

Source: `open-CP1-integrator-requests.md` §3. **Accepted.**

The CP1 states column reads "the step where a general hypothesis was fixed at one value before the proof had used it at every value it needed".

Why: `intro` is a SAFE move (05-02); without induction (chapter 08) it cannot turn a provable goal into an unprovable one. CP2's task (`induction` without `generalizing`) is where an early `intro` loses generality.

Changed: CURRICULUM §4.8, CP1 row.

### 16. "One written from prose with a witness"

Source: `open-CP1-integrator-requests.md` §4. **Confirmed.**

The statement written from prose is a `learner_defs` definition (`Bounded`) graded as a kills item (§5.1 kind 5), with a hidden witness tied to one of its theorems by `witness_applies`.

Why: a theorem statement the learner writes cannot be locked, and §5.1 kind 5 is the course's grader for a definition written from prose. The checkpoint's README explains the nine theorems about `Bounded` in its own words, so it does not need 12-04.

Changed: CURRICULUM §4.8, CP1 row (the reading made explicit).

### 17. CP1's paper item in two directions

Source: `open-CP1-integrator-requests.md` §5. **Accepted.**

CP1's paper item asks for one proof from paper to a reader and one from a Lean proof to paper, with two sentences comparing them.

Why: M84's truth is "practise both directions", and M84 is placed in this item. A checkpoint is not a lesson, so the 45-minute cap does not apply; the item's 20 minutes are in the checkpoint's time.

Changed: CURRICULUM §4.8, the `paper/` bullet.

### 18. The Essentials capstone's contract

Source: `open-capstone-essentials-integrator.md` §4. **Accepted.**

The Essentials capstone's AI hand-off audits a course-written contract (`audit/contract/CONTRACT.lean`) and its canned reply. The learner still writes their own `CONTRACT.lean` from `templates/` and discusses it in `MEMO.md`. "The learner's own contract" holds for the branch capstones.

Why: no exercise may need an API key, an account or a network call (§4.11, §5.6), so the reply must be a committed fixture, and a fixture can answer only a contract that exists when the course is built. `./prove ai-check --against` lands before 26-05, after Essentials ends.

Changed: CURRICULUM §4.12, "AI handoff step".

**Amended 2026-12-02 by ruling 0007 #1:** in a branch capstone the canned reply answers a course-written first draft; the learner tightens it into their own `CONTRACT.lean`, judges the reply with `./prove ai-check --against` both, and the graded verdict rests on the run against their own.

### 19. One name for capstone audit logs

Source: `open-capstone-essentials-integrator.md` §2 and §5. **Ruled: one file per capstone, `AUDIT-LOG/<name>-capstone.md`.**

The same holds for checkpoints, which already have `AUDIT-LOG/CP1.md` and `AUDIT-LOG/CP2.md`.

Why: capstones are built in parallel by different builders, and one file each avoids edits to a shared file; the existing `essentials-capstone.md` keeps its name.

Changed: AUTHORING §6, the `AUDIT-LOG/` line.

### 20. New `check.toml` keys

Source: `open-engine-06-12.md`, spec change 1. **Accepted.**

§7.8 now lists `axioms_by_name`, `witness_applies`, the table form of `hypotheses`, `constructs_deny`, `constructs_deny_by_name`, `tactics_require`, `term_only`, `one_tactic`, `forbid_local` and `names_used`, as `tools/Common/CheckToml.lean` decodes them.

Why: the decoder refuses any key §7.8 does not define, so the specification must name every key it accepts.

Changed: AUTHORING §7.8, the header-key table.

### 21. Graded answer files

Source: `open-engine-06-12.md`, spec change 2. **Accepted.**

`ANSWERS.toml` (read-the-state items and the predict parts of gates) and `VERDICTS.toml` (audit items) are the two graded answer files: the learner's copy ships with empty answers beside the item, and the protected copy sits in the `solutions/` mirror.

Changed: AUTHORING §5.1 kinds 2 and 8; §7.2, the `solutions/` paragraph.

### 22. Lab models and the Tactic Predictor's mode

Source: `open-engine-06-12.md`, spec changes 3 and 4. **Accepted.**

Tactic Predictor, Spot the Plausible Proof and Mutation Arena read hand-written models from `labs/models/<lab>/<key>.json`; a Tactic Predictor model sets `mode` to `tactic` (the default), `rewrite` or `territory`.

Changed: AUTHORING §7.13 (Tier A), §6 (the `labs/models/` line).

### 23. Registry entries before their schedule rows

Source: `open-engine-06-12.md`, spec change 5. **Ratified.**

A registry entry may land before its schedule row. Until the row exists, `./prove dev constructs` lists it as "registered, waiting for a schedule row" and leaves it out of the generated registry, so it introduces nothing.

Why: it lets the engine owner and the integrator work in parallel without any effect on the policy.

Changed: AUTHORING §3.7 rule 4.

### 24. Engine size review

Source: `open-engine-06-12.md`, spec change 6. **Review held; outcome: continue.**

Measured on 2026-12-01: 12,716 lines of Lean in `tools/` without `tools/selftest/` and `tools/registry/` (`find tools -name '*.lean' -not -path 'tools/selftest/*' -not -path 'tools/registry/*' | xargs wc -l`), about 9,100 of them neither blank nor comment. That is 6 % over the 12,000-line ceiling for the full engine, with the branch and Mastery features still to come.

The ceiling for the full engine is now 15,000 lines, measured the same way. Conditions:

- Every feature still to build (the checkpoint, capstone and sandbox commands that print "not implemented yet", and the feature-table rows from 26-05 on) gets a line estimate in its `DECISIONS/` entry before it is built, as §16.1 step 5 already requires.
- `AUDIT-LOG/engine.md` records the measured count after each engine round.
- If those estimates add up to more than 15,000, the engine owner proposes a consolidation before Phase 3 engine work starts, instead of a second raise.

Why: every line so far serves a feature the specification requires, and correctness checks are never cut (§16.3). The overrun is small, and the doc comments the course asks for are part of it.

Changed: AUTHORING §16.1 step 5.

### 25. New lesson syntax

Source: `open-site-front-door-and-labs.md` §1. **Ratified.**

`:::lab goal-tree model=<states key> [dead=<key>@<anchor>]`, `:::tree <key> dead=<key>@<anchor>`, `:::lab evaluation-stepper model=<key>`, `:::lab plausible-proof model=<key>`, `{{time NN code|math|both}}` and `{{fact <key>#<anchor> line}}`, as `site/README.md` describes them. Chapter builders may rely on them.

Changed: AUTHORING §3.2 (the `:::lab` and `:::tree` rows, the substitutions), §9.1 (the `line` field).

### 26. The repo strip on a phone

Source: `open-site-front-door-and-labs.md` §4. **Accepted.**

Below 760 px the repo strip is static, not sticky, and still starts collapsed. Above 760 px it stays sticky.

Why: on a phone the sticky strip covered Proof Theater's controls. The same path and command also sit in each lesson's IN YOUR EDITOR beat, so nothing is lost.

Changed: AUTHORING §10.2.

## What other owners do now

| Owner | Ruling | Action |
|---|---|---|
| integrator | 10 (blocking) | Add `{"lesson": "09-03"}` to the `split` row of `generated/schedule.tactics.json`; run `./prove dev tactics`, `node scripts/ci/split-check.mjs`. |
| integrator | 3 | Give 01-00 one constructs row, the union of the 01-01 to 01-05 rows with the operator items, in the schedule and `chapter.json` together; the same for 02-00. |
| integrator | 4, 7 | Mark the 00-03 row's items and `def` in the 01-01 row reading-only, once the engine reads the mark. Add `def` to 01-01 with or after the site's registry-based count, so 01-01 stays within six. |
| integrator | 5 | Place M10 in 01-00 (`site/misconceptions/M10.json` and `chapter.json`, one change). |
| engine | 7, 4 | A reading-only mark on schedule items, carried into `introducedBy`; check 12 and the reference check skip it; `{{name}}` and the "Notation so far" card still use it. Selftest rows. Then `./prove check <folder> --reference` and `--gate NN [--twin] --reference` on the real tree (expected: no verdict changes, see ruling 7's evidence). |
| engine | 14 | `./prove dev vacuity` reports "inlines a copy: not applicable" when the implementation's body uses only the logical core, and never counts a policy failure as caught. |
| engine | 8 | Optional: a `dev gen` lint that allows a proof region starting at a declaration header only under the conditions of §7.6. |
| engine | 24 | Line estimates for the remaining features; the measured count in `AUDIT-LOG/engine.md` each round. |
| site | 3 | The cap lint exempts `lane: math-fast` and checks the subset bound (or split-check does). |
| site | 5 | The COMMIT lint accepts three `commit` blocks when `lane: math-fast`. |
| site | 13 | The reference page's "how to ask for help" card, from the recipe chapter 11 supplies (its `CONCEPTS.md` section under 11-03). |
| site | 25 | Drop the "needs a DECISIONS entry" note in `site/README.md` for the six ratified forms. |
| chapter 01 | 5 | Turn 01-00's placement fold into commit c with its M10 callout, after the integrator places M10. |
| chapter 03 | 6 | Rewrite Gate 03 and its twin with `either` pairs; solutions, hidden fragments, mutants, interface table, HINTS; `./prove check --gate 03 [--twin] --reference` and the mutants on the real tree; `AUDIT-LOG/03.md`. |
| chapter 09 | 10 | After the row lands, re-run the `--reference` checks listed in `open-09-registry.md` on the real tree and record the verdicts in `AUDIT-LOG/09.md`. |
| chapter 11 | 13 | Link 11-03's PRACTICE to the reference card once it exists. |
| chapter 12 | 14 | The README sentence in 12-04-ex1 and 12-04-ex2; 12-04-ex1 may return to the brief's arithmetic `roundToTen` once the engine reports the probe as not applicable. |
| pilot owner | 1, 9 | In the first human pilot, time the 00-01 LAB, the 00-02 Proof Theater and 09-04's core beats. |
| chapter 00 | 1 | Only if the pilot misses the 15-minute proof-state target: add the `:::state` in 00-01. |
