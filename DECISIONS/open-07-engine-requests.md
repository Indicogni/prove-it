<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-07 Engine requests from the chapter 07 lead

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: §6 and the chapter half of §2 resolved 2026-12-01 by the chapter 07 fixer ("Chapter 07 fixer resolution", below); engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open question (engine owner). Recorded 2026-12-01 by the chapter 07 lead. Not blocking: every item has a workaround in the chapter files. The chapter does not edit `tools/`.

## 1. Message kinds for rewriting, `change` and `calc`

**Evidence.** On the pin, these errors have no tag and no text prefix in `generated/lean-kinds.json`, so the worker classifies them with the empty kind. The outcome grammar has no way to name that kind: `expect = "error unclassified …"` is parsed, but `Outcome.satisfiedBy` compares `"unclassified"` with the observed `""` and fails ("expected error unclassified change' tactic failed, pattern, got an error in your file", from `./prove check` on a first draft of `chapters/07-equality/demos/ChangeRefuses.lean`). The texts, from `lake env lean` with the worker's width:

| Proposed kind | Text prefix | Chapter 07 demo |
|---|---|---|
| `rewrite-no-occurrence` | ``Tactic `rewrite` failed: Did not find an occurrence of the pattern`` | `RwSeesSyntax.lean`, `BinderFence.lean`, `CalcEveryLink.lean` |
| `rewrite-motive` | ``Tactic `rewrite` failed: motive is not type correct`` | `DaggerFixes.lean` (deeper fold only) |
| `rewrite-invalid-argument` | `Invalid rewrite argument` | `RwInvalidArgument.lean` (M87) |
| `change-failed` | `'change' tactic failed` | `ChangeRefuses.lean` |
| `calc-invalid-step` | `invalid 'calc' step` | (term-mode `calc` whose last line misses the goal; not shipped) |
| `intro-failed` | ``Tactic `introN` failed`` | (`intro x` on a goal `(fun x => …) = …`; not shipped) |

**What the chapter does now.** Each of these is pinned inside a passing demo with `#guard_msgs`, and lessons quote the pinned block. Every `:::read-the-error` in the chapter uses a message that has a kind today: `rfl-failed` (07-01, `ZeroAddStuck`), `unsolved-goals` (07-02, `RwStopsShort`), `type-mismatch` (07-03, `DaggerSlot`), `unknown-identifier` (07-04, `FenceNameOutOfScope`), `omega-failed` (07-05, `OmegaProducts`).

**Request.** Add the kinds above to the probes behind `lean-kinds.json`, or let `error unclassified <regex>` match a message whose kind is empty. `rewrite-invalid-argument` is the same kind `DECISIONS/open-08-engine-message-kinds.md` asks for; one probe serves both chapters. When either lands, the chapter adds unpinned copies (`RwSeesSyntaxError.lean`, `BinderFenceError.lean`) so 07-02 and 07-04 can show the rewrite failure itself in a `:::read-the-error`.

## 2. A per-theorem tactic deny for Gate 07

**Evidence.** CURRICULUM.md, chapter 07: "Gate 07: part A, rewrite chains with `rw` and `calc` only (`tactics_deny = ["omega"]`); part B, two calculations where `omega` is allowed". `tactics_deny` applies to the whole item; the per-theorem keys that exist (`tactics_require`, `constructs_deny_by_name`, `term_only`, `one_tactic`) cannot refuse a tactic in one theorem only.

**What the chapter does now.** The gate brief makes every part A statement need a product of two unknowns that has to be multiplied out or reordered, which `omega` cannot do (`demos/OmegaTerritory.lean` pins the refusal on such goals), and sets `tactics_require` to `rw` for those theorems. `omega` may still close a linear link inside a part A `calc`; the gate README says so.

**Request.** `tactics_deny_by_name = { eval_one_mul = ["omega"], … }`, applied like `tactics_deny` to the learner part of the named theorems.

**Recorded deviation from CURRICULUM.md (round-1 fixer, 2026-12-01).** CURRICULUM.md asks for `tactics_deny = ["omega"]` on part A of Gate 07. The gate and its twin ship without it, because the deny cannot be scoped to part A (`omega` is allowed in part B). What enforces part A today: `tactics_require = ["rw"]` on every part A theorem, part A goals that `omega` refuses (products of two unknowns; mutant M7 of each gate checks one), and the README's "Part A: rewrite only". A learner can still finish a part A goal with rewrites and then `omega`. The engine and trust notes that used to sit in the learner README are now comments in `chapters/07-equality/gate/check.toml` and `gate/twin/check.toml`.

## 3. Proof Theater steps for a `calc` block

**Evidence.** `./prove goals` on a four-link `calc` (the square of a sum, `rw` reasons and a final `omega`) in a scratch copy lists 18 steps: the whole `calc` as one step with the full text, then for each link a mix of the link node, its `by` node, the `rw` tactic and the bare lemma term (`Nat.add_mul  ->  1 goals`). The anchors written at the end of each link line attach to different node kinds on different lines (the first to the `calc` node, the second to the `rw`, the third to the link). AUTHORING §8.4 says "`calcSteps` are labelled as calc links".

**What the chapter does now.** The 07-05 builder checks the rendered Proof Theater for the `calc` example and, if it is unreadable, uses `:::steps` on a `rw` chain for the lab and shows the `calc` example as source beside the paper version (figure I46).

**Request.** One step per `calc` link (its relation before and after, its reason), with the link line's anchor and SAFE/CHOICE label attached to that step, and no steps for `by` nodes or bare lemma terms inside a rewrite rule list.

## 4. A policy message that names the wrong lesson

**Evidence.** On a scratch copy, a reference with `rw [h] at hp` graded at 07-05 prints "`rw [h] at hp` is not available yet at lesson 07-05: it is introduced in 07-02, 07-03". `rw` is introduced in 07-02 and its location form in 07-03, which the Essentials path skips; the same run says of `funext x` "is introduced in 07-04, which the essentials path through lesson 07-05 does not include", which is the clearer wording.

**Request.** Name the form's own lesson and the path that skips it, as for `funext`.

**07-05 builder note (2026-12-01).** With each link's reason on its own line, an anchor on the reason line attaches to the `rw`/`omega` step, whose "before" is that link alone as a goal (`examples/SquareOfSum.lean`, anchors `q1`–`q4`); 07-05 uses that with `:::state`. The link nodes themselves still appear as steps with an empty "before" (rendered "No goals · closed"), plus one step per rewrite rule. The lab ships on `SquareOfSum` as it is; the request stands.

## 5. A check-12 message for a real library constant

**Evidence.** Check 12 refuses a constant that the course has not introduced with "`<name>` is not introduced in the course yet". For a name that is a real library lemma, such as `Nat.add_left_comm` in `07-02-ex2` (`a + (b + c) = b + (a + c)` in one step), that reads as if the learner had used something wrong or invented, when the guess was honest and correct Lean.

**What the chapter does now.** The `07-02-ex2` README says: "No rule from the lesson's table does it in one step (the library's `Nat.add_left_comm` does, but this item asks for the three-step regroup)".

**Request.** When the refused name is a constant of the environment (not a typo), word the finding as "`<name>` is a real lemma, but this item asks you to use only what the course has introduced (by lesson NN-LL)".

## 6. A message kind for a failed rewrite, again (07-ai1)

**Evidence.** Review round 2 asked to rework `07-ai1` so that the assistant cites a real lemma with the wrong left side, `rw [Nat.add_zero]` on `0 + e.eval = e.eval`, revealed by "Did not find an occurrence of the pattern". That message has no kind (§1), so the item's `expect` cannot name it: `Observed.describe` reports "error unclassified", and `Outcome.satisfiedBy` compares the kind `unclassified` with the observed empty kind.

**What the chapter does now.** The assistant writes `exact Nat.add_zero e.eval`; the first error is a type mismatch that prints both statements (`expect = "error type-mismatch"`), and the learner compares it with the two `#check` cards.

**Request.** With `rewrite-no-occurrence` (§1), the chapter switches the assistant's line to `rw [Nat.add_zero]` and `expect` to `error rewrite-no-occurrence`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1:** **Resolved.** Kinds `rewrite-no-occurrence`, `rewrite-motive`, `rewrite-invalid-argument`, `change-failed`, `calc-invalid-step` and `intro-failed` are in `generated/lean-kinds.json`, each with a probe in `tools/registry/core/Kinds.lean`. Also `error unclassified <regex>` now matches an error with no course kind (open-10-engine-requests §2).
- **§2:** **Resolved.** New key `tactics_deny_by_name = { thm = [...] }`: `tactics_deny` for the learner's part of one theorem (selftest row 232). AUTHORING §7.8 should list it (owner/integrator).
- **§3:** **Deferred, with an estimate.** One step per `calc` link with its anchor and label, and no steps for `by` nodes or rewrite-rule terms inside it: about 40 lines in `Worker.States`. Planned before chapter 20 (the `calc` lab of 07-05 ships on `SquareOfSum` as it is).
- **§4:** **Resolved.** A refused tactic names only the lessons of the forms that fit its shape: `rw [h] at hp` at 07-05 reads "is introduced in 07-03, which the essentials path through lesson 07-05 does not include …" (`Grade.tacticProblem`).
- **§5:** **Resolved.** An unregistered library constant reads "`Nat.add_left_comm` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced" (rows 116, 117, 138 updated).

## Chapter 07 fixer resolution (2026-12-01)

- **§6: resolved.** `07-ai1` now ships the assistant's line `rw [Nat.add_zero]` (starter `ZeroPlusRule.lean` and `output/Proof.lean.txt`), and `check.toml` says `expect = "error rewrite-no-occurrence"`. `output/MESSAGE.md`, `provenance.json`, the README (step 1 reads "Did not find an occurrence of the pattern" and "in the target expression"), HINTS 2 and `ANSWER.md` follow the new first error; the repair (`rw [Nat.zero_add]`) is unchanged. `./prove check 07-ai1`: "starter state: the AI item as shipped"; `--reference`: "goal met: pass". `generated/out/07-equality/ai/1-hallucinated-lemma/ZeroPlusRule.txt` shows "Tactic `rewrite` failed: Did not find an occurrence of the pattern ?n + 0 in the target expression 0 + e.eval = e.eval".
- **§2: applied (the recorded deviation is withdrawn).** Gate 07 and its twin now set `tactics_deny_by_name` with `omega` on the three part A theorems (`eval_mul_comm`, `eval_distrib`, `eval_factor`; `append_nil_mid`, `regroup`, `length_comm`), as CURRICULUM.md asks. Both READMEs say "Part A: rewrite only, no `omega`", and "What the grader checks" names it. Both `--reference` runs pass; on a scratch copy, `rw [Nat.add_mul]` then `omega` in `eval_factor` gives "policy: `omega` is not allowed in this exercise (line 49, OptimiserRules.eval_factor)". AUTHORING §7.8 does not list the key yet (owner or integrator, as the engine resolution says).
- **§1:** the kinds exist. The optional unpinned copies (`RwSeesSyntaxError.lean`, `BinderFenceError.lean`) that would let 07-02 and 07-04 show the rewrite failure in a `:::read-the-error` are not added in this round; the pinned demos stay correct. §3 stays deferred with the engine owner.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 done (kinds exist). §3 (one Proof Theater step per `calc` link, about 40 lines in `Worker.States`): **deferred, later**. Reason: not needed by any Mastery chapter (40 to 46 plan no `calc` lab), and 07-05 ships on `SquareOfSum` as it is; it goes with the consolidation pass after Release 3.
