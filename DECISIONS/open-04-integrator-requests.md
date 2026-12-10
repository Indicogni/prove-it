<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04 Integrator requests from the chapter 04 lead

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: §8 and the §1 follow-up resolved 2026-12-01 by the chapter 04 fixer ("Chapter 04 fixer", below); "Round 2 fixer" requests for 05 applied 2026-12-01 by the chapter 05 fixer ("Chapter 05 fixer", below); integrator requests resolved 2026-12-01 by the integrator ("Integrator resolution", below); open question (integrator). Recorded 2026-11-30 by the chapter 04 lead. Evidence comes from a policy spike: candidate reference solutions for every chapter 04 lesson, graded with `./prove --root <scratch copy> check <ID> --reference` against the current registries and `site/paths.json`, and from the chapter's demos (`./prove check chapters/04-the-proof-state`: 4 passed, 18 as expected, 0 not met).

## 1. Register `Nat.dvd_add` at 04-03 (blocking for 04-03-ex2m and the gate twin)

**Evidence.** A spike reference for 04-03 (`apply Nat.dvd_add`, then one `exact` per goal) is refused: "`Nat.dvd_add` is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced". `CURRICULUM.md` (chapter 04, "Two-handed pair") makes `apply Nat.dvd_add`, which leaves two goals, the chapter's math example. Chapter 05 asked for the same constant at 05-03 (`DECISIONS/open-05-integrator-requests.md` §6.2); 04-03 comes first on every path, so one row at 04-03 serves both chapters.

**What the chapter does now.** The `#check` card is `chapters/04-the-proof-state/demos/LibraryCards.lean` (pinned by `#guard_msgs`). Examples and demos use the constant freely (check 12 does not police them). Until the row exists, an exercise that needs it supplies the `apply Nat.dvd_add` line outside the GAP regions, so no learner line names the constant.

**Request.** Add `Nat.dvd_add` to the 04-03 row of `generated/schedule.constructs.json` and to 04-03's `constructs` in `chapters/04-the-proof-state/chapter.json` in one change (split-check compares them), and ask the engine owner for the registry row and its demo region (`tools/registry/core/Constructs.lean`). Chapter 04 then moves the supplied lines into the GAPs.

## 2. Figure I7 for 05-04

Figure I7 (the goal stack) has its home here and is drawn by the 04-02 builder. When `chapters/04-the-proof-state/figures/I7-the-goal-stack.svg` exists, the directive waiting in `DECISIONS/open-05-integrator-requests.md` §4 can go into 05-04.

## 3. Local misconception tags

`chapters/04-the-proof-state/chapter.json` now carries `local_tags` (shape `{tag, lesson, belief, truth}`, as in chapter 05): `prop-means-true`, `hyp-is-goal`, `dagger-is-gone`, `dagger-typeable` (04-01); `tactic-finds-its-goal`, `constructor-splits-all`, `bullet-is-layout` (04-02); `apply-one-goal`, `apply-always-safe` (04-03); `have-changes-goal`, `show-proves`, `suffices-safe` (04-04); `print-shows-script` (04-05); `error-means-false` (04-06); later added: `constructor-closes` (04-02), `suffices-two-goals` (04-04). `split-check` accepts the file. Chapter 04 also uses M6 (placed in 03-01) and M21 (placed in 04-03) as revisit distractors in later lessons; no data change is needed unless the coverage lint should see them.

## 4. Gate 04's two read-the-proof-state items

**Evidence.** `CURRICULUM.md` asks Gate 04 for two items where the learner picks "the tactic after which the goal became unprovable". The engine cannot grade a pick yet: `learner_defs` items need `kills` and `vocabulary`, and check 11 (vocabulary) is a stub until chapter 11; `either` slots land before chapter 06; audit verdict files land before chapter 12.

**What the chapter does now.** Each item is a locked theorem (a "repair"): the gate README shows a teammate's stuck attempt, generated from a demo, and the learner proves the same statement. Naming the step, and why the goal became unprovable there, goes into the learner's `NOTES.md` and is self-graded against a rubric in `HINTS.md` (`### 04-gate read-the-state rubric`). The README says which part the tool grades.

**Request (owner).** Decide whether a later release should grade the pick by tool (for example a protected answer file, like the audit `VERDICTS.toml` of chapter 12, applied to gates 04 to 07). No change is needed for Release 1.

## 5. The salvaged `splitPayout` example (04-04), rewritten

**Evidence.** The salvage index row "`splitPayout` explicit `have` steps" (`ProveIt/Ch14.lean` at `44839a1`) proves its spec with `unfold … at`, `dsimp only`, `omega`, `Nat.mul_le_mul_left` and `Nat.div_le_div_right`, all outside the 04-04 budget (AUTHORING §3.7 rule 8).

**What the chapter does now.** `demos/SplitPayout.lean` keeps the real function and pins three `#eval` results (including the rounding and the over-100 % fee). The 04-04 worked example reasons about it through named facts given as hypotheses (the fee fits when it is capped; the parts add up when the fee fits), the same explicit-`have` shape as the original, and its `:::not-proved` says the facts are assumed, not proved from the definition. Chapter 07's `omega` can prove them; no later lesson depends on this.

## 6. SAFE and CHOICE before chapter 05

AUTHORING §7.5 labels every step of a worked example in chapters 03 to 08, so chapter 04's Proof Theater shows the badges. Chapter 04 gives them a short plain definition at their first appearance (04-01 LAB) and its first wrong CHOICE in 04-03 (`demos/SumSplitDeadEnd.lean`); 05-01 keeps the precise definition ("kind of move"). If chapter 03 introduces the badges first, the 04-01 paragraph becomes a recap; the chapter 03 and 04 builders should agree the wording through the integrator.

## 7. Arithmetic tokens

`+`, `≤` and `<` have no construct rows (`DECISIONS/open-05-integrator-requests.md` §1), so chapter 04 keeps them out of learner lines: statements such as `a ∣ b + c` are supplied text, and no GAP asks the learner to write them.

## 8. The chapter's ℝ live link needs a Mathlib file

AUTHORING §2.7 asks every spine chapter from 03 to 12 for at least one `:::from-math` live-link item that touches ℝ or Mathlib. The math package has no `.lake` on the build machine, so chapter 04 cannot elaborate one (the same situation as `DECISIONS/open-05-integrator-requests.md` §5). **Proposal:** `math/chapters/04-the-proof-state/live/RealAddPos.lean` (namespace `RealAddPos`, `import Mathlib`) with `theorem sum_pos (a b : ℝ) (ha : 0 < a) (hb : 0 < b) : 0 < a + b := by apply add_pos; · exact ha; · exact hb` (one `apply` with a library lemma that leaves two goals, the ℝ twin of 04-03's `apply Nat.dvd_add`). Lesson 04-03's `:::from-math` fold then carries `{{live 04-the-proof-state/live/RealAddPos#sum_pos}}`. Until the file exists and passes in the math package, the fold states the real-number version in words without the link.

## 9. Promises chapter 05 already makes about chapter 04

Chapter 05's prose and recall lists name chapter 04 content; the chapter 04 briefs keep them true: card `04-02-a` is "which goal a tactic acts on", `04-02-b` is "goals and the focus dot `·`" (typed `\.`), `04-03-a` covers what both `intro` and `apply` do to a goal (05-01 and 05-03 describe it differently), 04-01 shows the `case` line above a goal and the dagger names, 04-03 calls `apply` with a hypothesis a CHOICE, 04-04 is "the divisibility chain" with `Nat.dvd_trans`, and 04-06 says the error appears where Lean noticed. 04-01 shows its `case` line with `:::state 04-the-proof-state/demos/FirstGoalOnly@f1 after` (a state produced by `constructor`, which 04-02 teaches), since no 04-01 move produces two goals.

## Round 1 fixer (2026-11-30)

- **§4 moved.** Graded name-the-step answers are now item 6 of `DECISIONS/open-04-gate-skill-checks.md`, with the other skill checks the grader cannot make.
- **§6 superseded.** SAFE and CHOICE are now defined in 04-03, at the `2 ∣ 1 + 1` dead end, with the kind-of-move wording of 05-01. 04-01 says only that the circle "marks a step that cannot make things worse" and points to 04-03; 04-02 and 04-06 point to 04-03. **For the chapter 05 integrator:** 04-03 qualifies SAFE for goals that share a hole: "`exact` and `assumption` are SAFE on a goal with no `?` holes; when goals share a hole such as `?b`, closing one fills it in the others, and the choice of term becomes a CHOICE" (`chapters/04-the-proof-state/demos/SharedHole.lean`; `demos/ApplyLeavesMiddle.lean` now labels `· exact hab` at `m2` `@choice`). 05-01's definition ("Closing a goal counts as safe") should say the same, or say "closing a goal with no `?` holes".
- **§9 updated.** 04-01 now shows the `case` line with `:::state 04-the-proof-state/demos/StateAnatomy@k1 before` (a real card inside a bullet, with case tag, objects, hypotheses, a dagger name and the goal). 04-03 now teaches `intro` with several names (`demos/IntroTwoNames.lean`), which 05-01 uses (`intro hSigned hEditor`). Card 04-02-a now answers "The tactics of this chapter act on the first goal only" (`show`, 04-04, picks the first goal that matches). The 04-03 and 04-04 titles no longer contain backticks: "Working backward: intro and apply", "Working forward: have, show and suffices".
- **Two-handed pair.** The CURRICULUM pair (code: a conjunction of two access checks; math: `apply Nat.dvd_add`) is split: the code half is 04-02 ("the three checks"), the math half 04-03 ("the divisor of a sum"). Reason: `constructor` is 04-02's move and `apply` 04-03's; one lesson cannot pair them without using a move before its lesson. Recorded in `AUDIT-LOG/04.md`.

## Round 2 fixer (2026-11-30)

- **Badge rule, option A (applies to 05).** Chapter 04 now defines a badge on a kind of move *together with the class of goals it is used on*: "`intro`, and `constructor` on a conjunction, are SAFE. `exact e` and `assumption` on a goal that shares no `?` hole with another open goal are SAFE … The same moves on a goal that shares a hole with another goal are a CHOICE. `apply` with a rule is a CHOICE." (04-03 REASON; CONCEPTS "The chapter on one card"). "Closing a goal counts as safe" is gone from 04.
- **Request for 05-02 (chapter 05 integrator).** State that `constructor` on `∨` is a CHOICE, and quote Lean's warning. On the pinned toolchain, `example (p q : Prop) (hq : q) : p ∨ q := by constructor; exact hq` prints (scratch, `lake env lean`):

  ```text
  warning: Tactic `constructor` applied constructor `Or.inl`, but `Or.inr` also matches the goal.

  Hint: Use `constructor!` to apply the first matching constructor without this warning:
    [apply] constructor!
  ```

  and then a type mismatch at `exact hq` (`hq` has type `q`, expected `p`): `constructor` picked the left side, and the goal `p` it left may be unprovable. Chapter 04 adds no `∨` demo (outside its construct budget); 05-02 is where `∨` and the CHOICE `left`/`right` are taught, so the sentence and a pinned demo belong there.
- **Card 04-02-a changed** (§9 above): "The first. Every move of 04-02 and 04-03 acts on the first goal only (`show`, lesson 04-04, is the one exception); to work on another, finish the first, or focus it with `·`." Chapter 05's RECALL descriptions of 04-02-a ("which goal a tactic acts on") still match.

## Integrator resolution (2026-12-01)

- **§1: resolved.** `Nat.dvd_add` is in a new 04-03 row, 04-03's `constructs` and its front matter; the engine registered it. Chapter 04 may move the supplied `apply Nat.dvd_add` lines into the GAPs (then rerun 04-03-ex2m and the gate twin with `--reference`). 05-03 needs no row of its own: 04-03 comes first on every path.

## Chapter 05 fixer (2026-12-01)

- **Round 2, badge rule (05-01): resolved.** 05-01 LAB and `CONCEPTS.md` now define a kind of move with "the class of goals it is used on", and "Closing a goal counts as safe" is replaced by "`exact` and `assumption` on a goal that shares no `?` hole with another open goal are safe (04-03): they close that goal and leave the others as they were, or fail." 05-02's `or_swap` paragraph says no goal there has a `?` hole.
- **Round 2, `constructor` on `∨` (05-02): resolved.** 05-02 "Safe moves and choices" states that `constructor` is SAFE on a conjunction and a CHOICE on a disjunction (it takes `Or.inl`, like `left`), and quotes the new demo `chapters/05-connectives/demos/ConstructorOnOr.lean`, which pins Lean's warning and the type mismatch under `#guard_msgs` (the text matches the scratch run above). The grid row for `∨` in 05-02 and `CONCEPTS.md`, and a "real mistakes" bullet in `CONCEPTS.md`, say the same.

## Chapter 04 fixer (2026-12-01)

- **§8: resolved.** `math/chapters/04-the-proof-state/live/RealAddPos.lean` (namespace `RealAddPos`, `import Mathlib`) holds `sum_pos (a b : ℝ) (ha : 0 < a) (hb : 0 < b) : 0 < a + b` by `apply add_pos`, `· exact ha`, `· exact hb`. Elaborated in the math package on the pin (`cd math && lake env lean …`: no messages; `./prove check math/chapters/04-the-proof-state`: "goal met: pass", axioms `propext, Classical.choice, Quot.sound`); with the two `exact` lines swapped it fails with a type mismatch, so the goal order `0 < a`, `0 < b` that the fold states is checked. On the pin `#check @add_pos` prints a generalised form (`b < c → 0 < a → b < c + a`), so the file pins no `#check` and the fold quotes none. 04-03's `:::from-math` fold now names the rule and carries `{{live 04-the-proof-state/live/RealAddPos#sum_pos}}`. The fact lands in `generated/facts/04.json` (`04-the-proof-state/live/RealAddPos`, 230 facts) because the engine now merges a chapter's core and math folders into one shard; before that change, a `dev facts` run let the math folder overwrite the chapter shard with 1 fact and delete the chapter's outputs (seen once in this round, then restored).
- **§1 follow-up: done.** The supplied `apply Nat.dvd_add` lines are gone. 04-03-ex2m: `dvd_sum_of` has one GAP g2 (the `apply` and both bullets), and neither GAP names its lemma, so the learner chooses between `Nat.dvd_trans` and `Nat.dvd_add` (README, hints 1–3, `check.toml` comment). 04-03-st: `dvd_double` has one GAP g2 starting with the teammate's `apply` (README step 3, hints 2–3). Prose mentions in 04-03 use `{{name Nat.dvd_add}}`. The gate twin's `check.toml` comment no longer says the constant is unregistered. `--reference` passes for both items, the chapter folder, `--gate 04` and `--gate 04 --twin`.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (verified): `Nat.dvd_add` is registered at 04-03; `either` slots, answer files and verdict files exist (rows 140 to 147, 173 to 177, 187 to 189). No engine item open.
