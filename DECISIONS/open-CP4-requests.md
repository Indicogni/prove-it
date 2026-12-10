<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-CP4 engine, CI, site and integrator requests from the CP4 builder

Status: engine sections resolved or deferred 2026-12-09 (see the last section). Before: open (§3 resolved by the site owner 2026-12-09; engine owner and site owner: §5; checkpoint owner or curriculum owner: §6 and §7; engine owner: §8; chapter 43 and 45 owners: §9). §1 and §2 are resolved by the CP4 master fixer (2026-12-09), with the engine owner to review the engine half (`AUDIT-LOG/engine.md`); §4 is a check with nothing to do. Nothing open blocks a learner's checkpoint verdict. Recorded 2026-12-09 by the CP4 builder; §6 to §9 added by the CP4 master fixer.

## 1. A checkpoint's `software/` and `math/` parts are alternatives (engine owner)

**Evidence.** CURRICULUM §4.8 gives CP4 "software and math variants of the `spec/` item"; a learner takes one. The site already treats sibling `software/` and `math/` folders of a set as alternatives in its time (`site/lib/sets.mjs`, `VARIANTS`; the built page reads "2 h, … one variant of each part that has a software and a math variant"). The engine does not:

- `Prove.setRule` (`tools/Prove/Sets.lean`) gives a checkpoint `required := parts`, every part. A learner walk on a scratch copy (`.prove-out/scratch/cp4/walk`) with every part passed except the variant not taken prints `CP4: not passed yet: math in its starter state`, exit 1.
- `Prove.partPath?` and `Common.partDir` read a part as one folder below the set (`spec`, `spec/twin`, `states/<k>-…`), so the layout of the site's own test fixture, `spec/software` and `spec/software/twin` (`site/test/mastery.test.mjs`), resolves to no item: `itemIdOfRel? "checkpoints/CP4-after-42/spec/software"` is `none`, and `jobsUnder` skips the folder as "a copy of an item folder".

**What the checkpoint does now.** The variants are top-level parts, `checkpoints/CP4-after-42/software/` and `math/`, each with `twin/`, the layout of the mastery drills (`D1-software`, `D1-math`). Their IDs are `CP4-software`, `CP4-software-twin`, `CP4-math`, `CP4-math-twin`; every one resolves, grades and passes `--reference`, and the site's variant rule applies to them unchanged. The README says, under "One limit of the grader today", that the verdict line names the variant not taken until this request lands, and defines the pass by the four part IDs.

**Request.** In `setRule`, for a checkpoint (neither drill nor capstone), put the parts named `software` and `math` into one `one_of` group and keep every other part in `required`; `mirrorParts` already lists both, so a deleted variant folder stays a missing part of its group. About ten lines and one selftest row (a checkpoint with both variants, one passed: "passed"; neither passed: "one of math, software must pass"). Moving the variants under `spec/` afterwards is optional and needs `partPath?`/`partDir` to accept two levels; if that is preferred, say so and the builder moves the folders, which are self-contained.

**Resolution (CP4 master fixer, 2026-12-09).** Done as requested, in `Prove.setRule` (`tools/Prove/Sets.lean`, `variantParts`): a checkpoint's `software` and `math` parts form one `one_of` group, every other part is required. Selftest rows 300 (neither variant passed: "one of math, software must pass (math in its starter state; software in its starter state)") and 301 (one variant passed, every other part passed: "CP1: passed (review, software, spec; …)") copy the planted drill's variants into the planted checkpoint. A learner walk on a scratch copy with the software variant, both states tasks and the review solved and `math/` untouched prints "CP4: passed (review, software, st1, st2; …)" and records `CP4` as a pass in `.prove-out/progress.json`. The README's "One limit of the grader today" paragraph is gone. The layout stays top-level (`software/`, `math/`).

## 2. `gate-attacks.mjs` does not run CP4's attacks (CI owner)

**Evidence.** `attacks()` in `scripts/ci/gate-attacks.mjs` scans `solutions/checkpoints/<cp>/spec[/twin]` only, so `node scripts/ci/gate-attacks.mjs --only CP4` finds nothing.

**What the checkpoint does now.** Every attack has a `WHAT.md` in the shape the script expects: `solutions/checkpoints/CP4-after-42/software/{cheats,accepts}/…` and `software/twin/{cheats,accepts}/…` (mutation items: the `mutants/` there are hand mutants that grade the learner's statement, not attacks), `math/{mutants,cheats}/…` and `math/twin/{mutants,cheats}/…` (kills items: both are attacks). They were run by hand with the script's procedure (copy over the starter on a scratch copy, `./prove --root <copy> check <ID>`, restore): every attack refused, every `accepts/` folder passed. The runner is `.prove-out/scratch/cp4/bin/attacks.sh` (not committed).

**Request.** Add `solutions/checkpoints/CPn-*/{software,math}[/twin]`, graded as `CPn-software[-twin]` and `CPn-math[-twin]`, to `attacks()`.

**Resolution (CP4 master fixer, 2026-12-09).** Done as requested in `attacks()`. `node scripts/ci/gate-attacks.mjs --only CP4`: "41 attacks run, 2 accepted variants run, 0 failed". `check-all.sh` runs the script without `--only`, so CI now runs them.

## 3. A site test assumes some old URL still waits for its page (site owner)

**Evidence.** `npm test`: `site/test/site.test.mjs` "build: the course repository builds; old URLs go to built chapters, or to the course map until they ship" fails with "50 redirects to built pages, 0 to the map". Its assertion is `shipped > 0 && waiting > 0`. A build with CP4's README moved aside listed the only waiting targets as `/learn/prove-it/chapters/cp4` and `cp4.html`, both to `/learn/prove-it/checkpoints/CP4/`; with CP4 built, nothing waits. (`dist.test.mjs` "branch fixes in the built site" also fails, on "Drills … in preparation" for the Mastery paths: drills exist in the working tree now, which is not CP4's change.)

**What the checkpoint does now.** Nothing; `node site/build.mjs` reports "lint: 0 errors", and the CP4 page, its time (2 h) and its part anchors are built.

**Request.** Assert `shipped > 0`, and `waiting > 0` only while `redirects.old.json` has a target with no page.

**Resolved (site owner, 2026-12-09).** The test asserts `shipped > 0` and that the redirects to the course map equal the old targets with no page; it also refuses any `_redirects` row that sends a page to itself.

## 4. CP4's place on the Mastery paths (integrator): checked, nothing to do

`DECISIONS/open-site-mastery-preflight.md` §4.1 asked to split the Mastery paths' chapter step at CP4. `./prove path mastery-software --list` and `./prove path mastery-math --list` (all three variants) already put `CP4` between `42-05` and `43-01`: the engine inserts a checkpoint after the last lesson of its `after` chapter. The CP4 policy (`Prove.setStep`) is therefore decided after chapter 42 on every Mastery path, and every reference passes "tactics within the CP4 policy". The commands chapters 43 and 44 add (`macro`, `elab`, `notation`, …) are refused in checkpoint regions anyway (`banned = "gate"`). No request; §4.1 of that file can be closed by its owner.

## 5. Generated states for checkpoint attempts (engine owner, site owner)

Same as `DECISIONS/open-CP3M-requests.md` §5, deferred there "with CP4's states task": the two `EXPLAIN.md` files describe goals read with `./prove goals` on `states/*/attempt/*.lean`, in prose, with a dated note, because `dev facts` does not cover checkpoint attempts. **Request:** generated facts for `checkpoints/*/states/*/attempt/*.lean`, so that an `EXPLAIN.md` can quote a goal or a line number with `{{fact …}}`.

**Added by the master fixer.** The protected `ANSWERS.toml` of states task 1 is keyed to a line number of `attempt/PushAttempt.lean` (`full_case_closed_at`, 34), and task 2's to one of `attempt/FrameAttempt.lean` (`error_line`, 30): a line added above the proof (a licence header, a longer docstring) breaks the protected answer with no check failing. Until the facts exist, a CI check (CI owner) that runs `./prove goals --json` on each attempt and compares the line of the step the protected answer names (the last step of the full case; the first failed step) with the answer would catch it. Both `EXPLAIN.md` files now point here; switching them to `{{fact …}}` is a blocker for rendering the states tasks as step lists on CP4's page, not for grading.

## 6. "Unseen domains" (checkpoint owner, or a curriculum owner ruling)

Added by the master fixer, 2026-12-09. **Evidence.** CURRICULUM §4.8 asks CP4 for "unseen domains". Three overlaps: the software spec item deduplicates a log by ID after retries, the domain of chapter 20's review (`chapters/20-programs-that-do-things/review/DedupeJobs.lean`: retried jobs, one per id, a completeness theorem); states task 1 is a sensor buffer that drops its oldest reading, the domain of 40-05-ex2 ("A sensor writes its readings into a ring buffer"), 11-03-ex2 ("the ring buffer back") and 07-03-ex2 ("the buffer slot"); the review is a ring buffer too. The build entry's "none of the domains appears in another chapter's exercises" was wrong (corrected in `AUDIT-LOG/CP4.md`). **What the checkpoint does now.** The software twin's implementation is now its own (`addNew`, one pass with an accumulator), so a retake does not reuse the primary's proof; the domains are unchanged. **Request.** Either move states task 1 or the review off ring buffers and the software spec item off deduplication by ID (each move rebuilds a graded part: its files, answers, mutants or hidden checks and attacks), or rule that a domain the learner met in a different task shape counts as unseen for CP4, and say so in CURRICULUM §4.8.

## 7. Does a learner-written definition count as "write a contract"? (curriculum owner)

Added by the master fixer, 2026-12-09. **Evidence.** CURRICULUM's CP4 row says "write a contract" for both variants, and AUTHORING §3.3 puts chapters 40 to 45 at stage IV ("the learner writes every statement"). The software variant has the learner write `spec`, the statement the mutation check grades. The mathematics variant supplies every theorem and has the learner write the definition `IsPeriod`, graded by kills, as CP3-M's spec item does. Both READMEs now say "stage IV" (they said "stage II", copied from CP3-S), and the mathematics one says that the statement the learner writes is the definition. **Request.** Rule that a definition graded by kills is the mathematics form of a contract, or ask for a learner-written statement in the mathematics variant (for example "the shifts a sequence repeats after are the multiples of its period", graded by kills), which adds a part to a timed item.

## 8. A graded `tag` in `VERDICTS.toml` (engine owner)

Added by the master fixer, 2026-12-09. **Evidence.** The CP4 row of CURRICULUM asks the classify part "Which taxonomy tag?", and states task 1 grades a tag through `ANSWERS.toml`, but `Prove.gradeAudit` refuses any field of a verdict other than `verdict` and `evidence`, so no audit grades a tag. **What the checkpoint does now.** The flaw classes now differ between the software variant (statement-weakened, correct, axiom-smuggled) and its twin (correct, spec-gaming through an edited supplied definition, statement-weakened). **Request.** An optional protected `tag` (a list of accepted tags from `ai/TAXONOMY.md`), with the learner's `tag` field graded like an answer, and its wrong-answer message naming the lesson only.

## 9. The agreed-contract rule for other audits (chapter 43 and 45 owners)

Added by the master fixer, 2026-12-09. **Evidence.** A verdict with `shows` used to be rerun against the learner's own `--against`, so an accept could be earned against a contract the learner wrote with a statement dropped (reproduced on CP4: "goal met: every verdict matches"), and a reject's `shows = ["statement-lock"]` matched ai-check's `passed:` summary line. The engine now never matches a `passed:` line, for every item, and a protected verdict may name the agreed contract with `against`: an `ai-check` evidence command must then name it after `--against`. CP4 uses it in all four variants. **Request.** 45-gate (`p1`, `p2`), 45-gate-twin (`t2`, `t3`, `t5`), 45-03-ex1 (`b`) and 43-05-ex2 and 43-05-ex2m (`pr1`) name a contract the learner can see in `reference_against`; adding `against` with the same path closes the same hole there. The capstone hand-offs and 45's `p5`/`t6` compare with a contract the learner writes, so they keep `reference_against` only.

## Engine owner resolution (Mastery fixes, 2026-12-09)

Engine sections in this round's list:

- **§5 Facts for checkpoint attempts: deferred** (about 25 lines: `dev facts` walks the checkpoint folders and keys `checkpoints/CPn-*/states/*/attempt/*.lean`). Until then the CI line-number check is the CI owner's (a script that compares the protected `ANSWERS.toml` line answers with `./prove goals --json` on each attempt).
- **§8 A graded `tag`: done.** A protected verdict may list accepted tags (`tag = ["statement-weakened"]`); the learner's table then needs a `tag` field, graded like an answer: a wrong tag names the lesson, never the tag, and a missing one is "no `tag` yet". Optional `noun` names an entry in messages. Selftest rows 310, 311 (planted item `05-06-ex4`). CP4's classify part may adopt it.
