<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-CP1 Integrator and site requests from the checkpoint 1 builder

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); the checkpoint owner's follow-ups (§2 restore, §6 notices, the two M6 mutants) resolved 2026-12-01 ("Checkpoint owner resolution", below); §3, §4 and §5 resolved 2026-12-01 by the owner (DECISIONS/0006 #15 to #17); otherwise open question (integrator, site owner). Not blocking for the checkpoint files; §3 and §4 record deviations from CURRICULUM.md §4.8 for the integrator to accept or rule on. Recorded 2026-12-01 by the CP1 builder. Site requests resolved 2026-12-01 by the site owner (1; a note under each).

## 1. A checkpoint page on the site

**Evidence.** AUTHORING §10.1 lists `/learn/prove-it/checkpoints/CPn/`; `node site/build.mjs` builds 102 pages and none for a checkpoint. `site/paths.json` already names `checkpoints/CP1-after-07` and places CP1 after chapter 07 on every path.

**What the checkpoint does now.** It is terminal-first: `checkpoints/CP1-after-07/README.md` holds the rules, the order of the parts, the commands, the pass criteria and the persona notes, and each part has its own task file.

**Request.** A page per checkpoint that renders `README.md` and links each part's task file, without the answer keys; the transfer probes and the classify questions could render as `commit` blocks once the page exists (their answers are in `solutions/checkpoints/CP1-after-07/{transfer,classify}/ANSWERS.md`). The time in the README's front matter (`minutes: 126`) is the sum of the parts' `minutes` by hand; AUTHORING §4.8 asks for a generated estimate.

**Site owner, 2026-12-01: resolved.** `/learn/prove-it/checkpoints/CP1/` (and `/checkpoints/`) render the README and every course-written task file of the parts (never `PR.md`, code or `solutions/`), with a time generated from the parts' front matter that names the parts without one. The path pages link the checkpoint. `site.json` `graders_pending` marks it "grader not available yet" until the engine's `--checkpoint` ships.

## 2. Construct rows for `+`, `*`, `<` and `≤` (the request of open-07-integrator-requests.md §1)

**Evidence.** In a learner region at lesson 07-05, `exists d + 1` prints "policy: `d + 1` is not part of the course yet, so it cannot be used here (construct `«term_+_»`)" and `exists Nat.succ d` prints "`Nat.succ` is not introduced in the course yet" (policy spike on the scratch copy).

**What the checkpoint does now.** Every witness its references need is a variable, a numeral or a function of the file applied to one, and every arithmetic step is `omega` after `unfold`, so the spec, the twin and the review pass `--reference` on the current registries. Two texts say so and change when the rows land:

| File | Text to change when the rows land |
|---|---|
| `checkpoints/CP1-after-07/spec/README.md` | the sentence "Until the course registers `+`, `*`, `<` and `≤` for your own lines, …" in the tactic policy paragraph |
| `solutions/checkpoints/CP1-after-07/review/REVIEW-ANSWER.md` | "At this checkpoint the check refuses both: a statement you write cannot use `+`, `-`, `<` or `≤` yet …" (a corrected helper becomes an accepted fix) |
| `checkpoints/CP1-after-07/review/REVIEW.md` | step 3, from "And lines you write yourself cannot use `+`, `-`, `<` or `≤` yet" to the end of that sentence |
| `checkpoints/CP1-after-07/review/QuotaWindows.lean` and its solution | the helper region's GAP comment, "your own lines cannot use `+`, `-`, `<` or `≤` yet" (the open line must stay the same in both files) |

## 3. Deviation: the first proof-state task

CURRICULUM.md §4.8 asks CP1 for "the step where an early `intro` fixed a variable and lost generality". `intro` cannot be that step: it is a SAFE move (05-02), it never turns a provable goal into an unprovable one, and without induction (chapter 08) an introduced variable cannot be needed at another value of the goal itself. CP2's task (`induction` without `generalizing`) is where an early `intro` really loses generality. CP1's task 1 (`states/1-the-fact-used-up-too-soon/`) keeps the idea in the form chapters 00–07 can show: after `intro h t`, `specialize h t` fixes the general hypothesis at the first value, and the proof needs it again at `s j`, a value that exists only two steps later. The answer key says why `intro` was not the step. **Request:** amend the CP1 row's states column to "the step where a general hypothesis was fixed at one value before the proof had used it at every value it needed", or rule otherwise. <!-- lint-allow: number reason=section and lesson numbers, not counts -->

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #15).** Accepted. CURRICULUM §4.8's CP1 states column now reads "the step where a general hypothesis was fixed at one value before the proof had used it at every value it needed".

## 4. Reading of "one written from prose with a witness"

CURRICULUM.md §4.8 gives CP1's spec task as "prove-or-refute four quantified statements; one written from prose with a witness". The checkpoint reads it as: Part A, four `either` pairs (§7.8) with supplied statements; Part B, one statement written by the learner from prose, as a `learner_defs` definition (`Bounded`) graded as a kills item (§5.1 kind 5: two reference objects, three mutants, a family on each side, a necessary theorem), with the hidden `first_three_witness` applying that theorem, tied by `witness_applies`. A learner-written theorem statement cannot be locked, so a definition pinned by kills is the course's way to grade a statement written from prose. **Request:** confirm, or name another reading.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #16).** Confirmed: a `learner_defs` definition graded as a kills item, with a hidden witness tied by `witness_applies`. CURRICULUM §4.8 now states this reading.

## 5. Misconception M84, and a deviation in the paper item

`site/misconceptions/M84.json` places M84 in the CP1 paper item. `checkpoints/CP1-after-07/paper/README.md` is that item: one proof from paper to a reader and one from a Lean proof to paper, with a rubric under `solutions/checkpoints/CP1-after-07/paper/` whose part 3 is tagged M84. No data change is needed.

**Deviation.** CURRICULUM.md §4.8 asks for "one proof written in prose". The item asks for two, one in each direction, plus two sentences comparing them, because M84's truth is "practise both directions"; this is why the item takes 20 minutes. **Request:** accept the two-direction reading, or rule that the Lean-to-paper half moves to a chapter.

**Owner ruling (2026-12-01, `DECISIONS/0006-owner-rulings-spine.md` #17).** Accepted. CURRICULUM §4.8's `paper/` bullet now asks CP1 for one proof in each direction and two sentences comparing them.

## 6. CP1 is not shippable until engine §1 lands (status, recorded by the CP1 review round)

**Evidence.** `./prove check --checkpoint 1` exits 2 with "not implemented yet"; `./prove check checkpoints/CP1-after-07/review` and `…/spec` print "nothing to check" and exit 0 (open-CP1-engine-requests.md §1, §4). No learner can reach the "goal met: pass" the pass criteria of the blank page, its twin and the review ask for.

**What the checkpoint does now.** `README.md` carries a notice under its first paragraph and a "How to check today" section (a copy in `my-proofs/`, `./prove axioms`, `./prove goals <file>:<line>`, the states folder); each "Done when" says the command does not grade yet.

**Request.** Do not list CP1 on a path page as available until engine §1 lands. When it does, remove the notices (search the checkpoint for "Not gradable yet", "How to check today" and "does not grade yet") and walk the checkpoint once through `--checkpoint 1`.

## 7. Coverage: chapters 00 to 07

CURRICULUM.md says CP1 covers chapters 00–07. The first build's front matter said 03–07 and no item touched chapter 02. The review round added classify question 3 (e), a structure update read back by `rfl` (02-01, M57), and names the chapter 00 and 01 content the items use: the states task 2 reads the input a failed `omega` names (00-02), and classify questions 3 and 10 ask what a definition computes (01-05). `covers` is now 00–07. "What it covers" names the lessons on every path and says that 06-02, 07-03 and 07-04 (not on the Essentials path) are not needed. **Request:** none, unless the integrator wants a heavier chapter 02 item.

## 8. A lint for answers in shipped `check.toml` comments

**Evidence.** The first build's shipped `spec/check.toml` gave the truth pattern of the four pairs and the readings the kills catch; the states sidecars named the step and the working witness; `review/check.toml` named the flaw and the fix. All of them sit next to the task, and the checkpoint is on the honour system for answers.

**What the checkpoint does now.** Every shipped `check.toml` under `checkpoints/CP1-after-07/` points at the answer file under `solutions/` and holds no answer; the maintainer notes moved to `solutions/checkpoints/CP1-after-07/spec/Hidden.lean` and `spec/twin/Hidden.lean`.

**Request.** A lint (owner of the repository lints): under `checkpoints/`, a `check.toml` comment may not name a theorem of the item's `either` pairs together with "true", "false", "statement" or "negation", and may not quote tactic text. Gate `check.toml` files in chapters follow the same rule by convention already.

## Integrator resolution (2026-12-01)

- **§2: resolved.** The rows landed; the CP1 texts listed in this file's table may change (checkpoint owner).
- **§6: unblocked.** Engine §1 has landed: `./prove check --checkpoint 1` grades the spec and the review ("CP1: not passed yet: review in its starter state; spec in its starter state"), and with `--reference` the folder reports "CP1: passed (review, spec …)". The path pages may list CP1. The checkpoint owner removes the notices ("Not gradable yet", "How to check today", "does not grade yet" in `README.md`, `review/REVIEW.md`, `spec/README.md`, `spec/twin/README.md`) and walks the checkpoint once.
- **§8: resolved.** `node scripts/ci/answer-leak-lint.mjs` fails when a comment in a shipped `check.toml` under `checkpoints/` names an `either`-pair theorem beside "true", "false", "statement" or "negation", or quotes tactic text (`by <tactic>`, or a code span that starts with a registered tactic). `integrity.yml` and `check-all.sh` run it. With `--gates` it also reports chapter gates as warnings: 40 comment lines in gates 03, 04, 07 to 12 quote tactic text today (11-gate's notes also name each part's kind), which the chapter owners should move to their hidden fragments.
- **New, for the checkpoint owner.** With `Nat.lt_irrefl` introduced at 06-03 (`open-06-integrator-requests.md` A), the mutants `solutions/checkpoints/CP1-after-07/spec/mutants/M6` and `spec/twin/mutants/M6` (refute a claim with `Nat.lt_irrefl`) are no longer refused: `node scripts/ci/gate-attacks.mjs --only CP1` reports "goal met: pass" for both. Their comment "Killed by the tactic policy: `Nat.lt_irrefl` is not introduced in the course" is no longer true. Drop them or replace them with attacks that must fail.

## Checkpoint owner resolution (2026-12-01)

- **§2 restore: resolved.** The four texts of the §2 table now describe the course as it is. `spec/README.md`: a witness may be any expression (`t + 1` as well as `t`) and a `have` may state a comparison of its own, with the arithmetic left to `omega` after `unfold`; `spec/twin/README.md` says the same in its summary. `REVIEW-ANSWER.md`: a corrected helper is an accepted fix, with two that pass (`quota_step` with `hw`, used by `rw [quota_step w hw]`; `seven_le` under `hw`, used by `exact`). `REVIEW.md` step 3: "Whatever stays in the helper region must be proved, and it may use the same symbols as the rest of the file." The GAP comment of the helper region reads "What stays here must be proved." in the starter and the solution (same open line). Checked on `.prove-out/scratch/cp1-fixer-r2/`: both corrected helpers give "goal met: pass" for `CP1-review`, and a spec with `exists t + 1`, a `have` on `backoff k < backoff k` and one on `backoff k + 1 ≤ 2 * backoff k + 1` gives "goal met: pass" for `CP1-spec`.
- **§6: resolved.** The notices are gone from `README.md` (the notice and "How to check today"; the command table lists `--checkpoint 1`, `--twin`, the part folder and the states folder as working, and says what the starter run prints), `review/REVIEW.md` (step 1 runs the check in place; "Done when" has no caveat), `spec/README.md` and `spec/twin/README.md`. Walked once through `--checkpoint 1` on the scratch copy: starter "CP1: not passed yet: review in its starter state; spec in its starter state"; review fixed, "CP1: not passed yet: spec in its starter state"; spec done with a learner-written `t + 1` witness, "CP1: passed (review, spec; …)", and `./prove progress` records `CP1-review`, `CP1-spec` and `CP1`. `site/site.json` `graders_pending` no longer lists `CP1`, so the site drops "grader not available yet" for it.
- **M6 mutants: resolved.** `spec/mutants/M6` and `spec/twin/mutants/M6` now refute with `Nat.lt_asymm` (not introduced in the course); their `WHAT.md` says why the `Nat.lt_irrefl` version was retired. `node scripts/ci/gate-attacks.mjs --only CP1`: "16 attacks run, 16 refused"; both M6 fail with "policy: `Nat.lt_asymm` is a real library name, but it is not introduced in the course yet".
- **§7 and the shared checkpoint shape (`open-CP2-requests.md` §10): resolved** 2026-12-01 by the CP1 spine fixer. `covers` in `README.md` now lists the lessons the parts use (00-02, 01-05, 02-01, 03-01, 04-02 to 04-04, 05-01 to 05-06, 06-01, 06-03 to 06-06, 07-01, 07-02, 07-05), as CP2's does. The states tasks are graded items in CP2's form (`CP1-st1`, `CP1-st2`: an `ANSWERS.toml` per task and a locked proof in `WaitsFix.lean` or `QuotaFix.lean`; the attempts moved to `attempt/`); the self-checked `solutions/…/states/ANSWERS.md` became a protected `ANSWERS.toml` and an `EXPLAIN.md` per task, and a wrong answer prints "revisit" with its lesson. `./prove check --checkpoint 1` now grades four parts (`AUDIT-LOG/CP1.md`).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- The engine half of §6 (`--checkpoint`) landed on 2026-12-01. No engine item open.
