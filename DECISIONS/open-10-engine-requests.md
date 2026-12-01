<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-10 Engine requests from the chapter 10 lead: message kinds for automation failures

Status: open question (engine owner). Not blocking: the chapter pins each message with `#guard_msgs` today and reads errors with existing kinds; §3 is the restore table. Recorded 2026-12-01 by the chapter 10 lead. The chapter does not edit `tools/`.

## 1. Five message kinds that chapter 10 reads

**Evidence.** `./prove check chapters/10-automation/demos/SimpLoop.lean` with a sidecar `expect = "error unclassified"` (scratch run, before the file was pinned):

```text
10-automation/demos/SimpLoop  SimpLoop.lean
elaborated: 1 error (line 25: Tactic `simp` failed with a nested error:)
chapters/10-automation/demos/SimpLoop.lean:25:2: error: Tactic `simp` failed with a nested error:
maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
goal not met: expected error unclassified, got an error in your file (see the error above)
```

`generated/facts/10.json` recorded `"first_error_kind": ""` for it. The other four messages below have no kind either (each is pinned verbatim in the demo named):

| Proposed kind | Text prefix on this pin | Demo that pins it |
|---|---|---|
| `simp-failed` | ``Tactic `simp` failed with a nested error`` | `chapters/10-automation/demos/SimpLoop.lean` |
| `simp-no-progress` | `` `simp` made no progress`` | `chapters/10-automation/demos/SimpNoProgress.lean` |
| `max-recursion` | `maximum recursion depth has been reached` | `chapters/10-automation/demos/DecideLimit.lean` |
| `grind-failed` | `` `grind` failed`` | `chapters/10-automation/demos/GrindBlackBox.lean`, `GrindMissingHyp.lean` |
| `try-failed` | ``Tactic `try?` failed`` | `chapters/10-automation/demos/TryNothing.lean` |

**Request.** Add the five kinds to the probe file that writes `generated/lean-kinds.json`.

## 2. `expect = "error unclassified"` can never be met

**Evidence.** `Observed.describe` (`tools/Common/Outcome.lean`) prints an error whose kind is empty as `error unclassified`, but `Outcome.satisfiedBy` compares the expected kind `unclassified` with the observed kind `""`, so the outcome the engine itself suggests cannot be declared (the run in §1).

**Request.** Either let `error unclassified` match an error with no kind, or make the parser refuse `unclassified` with a message that points to `lean-kinds.json`.

## 3. What the chapter does now, and the restore table

Every demo in §1 wraps the failing command in `#guard_msgs` and passes, so `./prove dev facts --only 10 --check` is clean and the exact text is pinned. Lessons read errors with kinds that exist:

| Lesson | `:::read-the-error` today | When the kinds land |
|---|---|---|
| 10-01 | `10-automation/demos/SimpOnlyMissing` (`unsolved`) | keep; add the loop as a second annotated error from an unpinned copy of `SimpLoop` (`expect = "error simp-failed"`) |
| 10-02 | `10-automation/demos/OmegaProduct` (`omega-failed`) | no change |
| 10-03 | `10-automation/demos/OmegaCongruence` (`omega-failed`); the grind report is quoted as fragments of the pinned docstring that contain no `⊢` | switch to an unpinned `GrindBlackBox` (`expect = "error grind-failed"`) and read the whole report |
| 10-04 | `10-automation/demos/FirstLastError` (`decide-free-variables`) | no change; `TryNothing` may become an error file (`expect = "error try-failed"`) |
| 10-05 | `10-automation/demos/SumToAtoms` (`omega-failed`) | no change |

Restore step: for each switched demo, delete its `#guard_msgs` line and docstring, add `<Name>.check.toml` with the new `expect`, rerun `./prove dev facts --only 10` and `--check`, then replace the docstring fragments quoted in the lesson with `:::read-the-error` or `{{output …}}`.

## 4. A note for the policy messages (no change needed)

A scratch spike at 10-04 confirmed that a pasted `try?` suggestion with a configuration option is refused with "this option is not available yet: `+arith` in `simp +arith`". Lesson 10-04 teaches this as the reason to shrink a suggestion before keeping it; the wording is good as it is.

## 5. Fixer round 1 (2026-12-01): requests from the chapter 10 review

None of these blocks the chapter; each has a workaround in place, named below.

1. **Unused `simp` arguments (grading).** 10-01-ex1 asks for a shrunk `simp only` list. A list with an unused lemma passes (walk: `simp only [totalWait, Nat.add_zero, Nat.zero_add]` → "goal met: pass"); only Lean's own `linter.unusedSimpArgs` warning names it. Request: an opt-in check (for example `simp_args = "all-used"`) that fails on that linter warning. Today the README says the check does not grade minimality.
2. **Wording for a denied tactic.** With `tactics_deny = ["simp", "simp_all"]`, `simp [totalWait_cons]` is reported as "this form of `simp [totalWait_cons]` is not available yet" (10-ai1 walk), while `simp?` gets "is not allowed in this exercise". Request: use "not allowed in this exercise" whenever the refusal comes from `tactics_deny` (same as `open-10-01-simp-lesson.md` §4).
3. **`tactics_require` should count only goals that come from the theorem.** A decoy `have _t : 1 = 1 := by grind` satisfies `tactics_require = { … = ["grind"] }` in 10-03-ex1 and 10-03-ex2. Request: count a required tactic only when it runs on a goal that descends from the locked statement's goal.
4. **Deny `grind` modifiers and anchors.** `grind [= f]` and `grind only [f, #5cb9, …]` pass the policy (10-04-ex2 walk with `#7034`), so lesson 10-04 now says that check is the learner's. Request: registry predicates for the `=` (and `←`, `→`) modifiers and for anchor arguments, so an item can deny them.
5. **Gate-leak scan over exercises.** `./prove dev facts` flags a gate statement proved in a lesson, example or demo, but not in an exercise or its solution: twin A1 duplicated Warm-up 10-02-ex1 g2 unnoticed (`open-10-gate-builder.md` §4). Request: extend the scan to `exercises/` and `solutions/…/exercises/`.
6. **Territory mode with no closing candidate.** The Tactic Predictor refuses a territory anchor where no candidate closes the goal ("territory mode needs a candidate that closes the goal"). The review asked for a row on which every candidate fails (`square_le_square`); the chapter added `apply_eq` with `simp_all` as its only closer instead, and `square_le_square` cannot be proved in a 10-02 example with registered names anyway. Request: allow an anchor marked `"none_close": true`.
7. **Show `Try this` next to a refusal.** A CLI-only learner never sees the `simp?` or `try?` suggestion: `./prove check` prints the policy refusal, and the suggestion is only in the raw log ("line 20:2: information: Try this: …"). Request: when the policy refuses `simp?`, `try?` or `exact?`, echo the info-level `Try this` message under the refusal. Today 10-01-ex1 and 10-04-ex1 tell the learner to search the raw log.
8. **Per-item NOTES sections.** `./prove notes 10` writes one section per lesson with the three EXPLAIN IT prompts. Items such as `10-review` and `10-ai1`, and exercises that ask for a prediction, have no section of their own. Request: add a `## <item id>` section for each review, AI item and gate paper, or document where such notes go. Today the READMEs tell the learner to add the heading.
9. **Witness message after an error.** When an error in the learner's file makes Lean insert `sorry`, the witness line reads "still contains sorry", which suggests the learner wrote one (10-02-ex2). Request: when the file has an error, report the witness as "not checked: the file has an error" instead.

## 6. Fixer round 2 (2026-12-01): free-text answers, decoy routes, territory anchors

None of these blocks the chapter; each has a workaround in place.

1. **Compare free-text answers with whitespace removed around operators.** `Prove/Audit.lean` trims an answer and collapses runs of spaces, but keeps single spaces, so `first|decide |omega` does not match `first | decide | omega`, and a correct learner is told to "look at the proof state again". **Evidence:** 10-04-st `[reorder]`, 10-02-st `[hypothesis_line]`/`[negated_goal_line]`, 10-03-st `[missing_fact]` (`hValid:minMs≤maxMs`). **What the chapter does now:** each protected `ANSWERS.toml` enumerates the spacing variants of every accepted answer (spaces around `|`, `-`, `≥`, `>=`, `≤`, `<=`, `:`, `:=`, with and without the `hValid :` prefix); 10-04-st's `reorder` alone lists 32 strings. **Request:** compare answers after removing whitespace next to operator characters (`| - + ≤ ≥ < > = : ,` and their ASCII forms), or after deleting all whitespace when the protected answer is code-like; then the lists can shrink back to one spelling each.
2. **Extend §5.3 (decoy `grind`).** Re-verified on a scratch copy: `have _t : 1 = 1 := by grind` satisfies `tactics_require` in 10-03-ex1 (then `fun_cases … <;> omega`), 10-03-ex2 (then `unfold`, `split`, `omega`) and 10-03-ex2m (`steps_closed_form` by `induction k`, `simp`, `rw [hf]`, `omega`); each prints "goal met: pass". **Request:** count a required tactic only when it runs on a goal that descends from the locked theorem's goal (not on a `have` whose type the learner wrote). Each item's `EXPLAIN.md` now names its decoy as a non-solution.
3. **Extend §5.1 (unused `simp` arguments) to a failure.** In 10-01-ex1, whose skill is shrinking a suggestion, a `simp only` list with an unused lemma passes with only Lean's `linter.unusedSimpArgs` warning. **Request:** an opt-in key (for example `simp_args = "all-used"`) that turns that warning into a failed check; 10-01-ex1 would set it. Its `EXPLAIN.md` names the unshrunk call as a non-solution.
4. **"This line closes every goal" (10-04-ex2m).** `names_used = { four_facts = ["refine", "all_goals", "first"] }` checks that the words occur, not that the `first` line closes every goal. `all_goals first | decide | skip`, then `· omega` and `· simp`, passes on a scratch copy. `one_tactic` cannot express it, because the learner's part is two tactics (`refine`, then the `first` line). **Request:** a key such as `closes_all = { four_facts = "all_goals" }` that requires the named tactic to leave no goal, or `tactics_deny_by_name` so the item can refuse `skip` and bullets. Its `EXPLAIN.md` names the route as a non-solution.
5. **Territory anchors with no closer, restated (§5.6).** Review round 2 asked 10-02's Tactic Predictor to include the hook claim `x - 1 + 1 = x` (no hypothesis), on which every candidate fails, so that the lab shows the third outcome. Two things stop it: the lab refuses an anchor with no closing candidate ("territory mode needs a candidate that closes the goal", `tools/Prove/Dev/Labs.lean`, `site/lib/labdata.mjs`), and an anchor must be a step of a proof in a file that compiles, which a false claim cannot be. **What the chapter does now:** the lab's caption and prompt say every goal has at least one closer and the last goal has a different candidate set; the prompts are neutral ("Which candidates close it?"); the third outcome is taught by `:::read-the-error …/OmegaHook` and the new `:::deeper` on `demos/OmegaHookTrace.lean`. **Request:** an anchor kind that points at a failing demo goal (for example `{"demo": "10-automation/demos/OmegaHook", "theorem": "sub_add_one", "none_close": true}`), run like the other anchors.
