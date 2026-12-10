<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-04 Engine requests from the chapter 04 lead

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); §1 resolved 2026-12-01 by the engine owner (below); otherwise open question (engine owner). Recorded 2026-11-30 by the chapter 04 lead. None of these blocks the chapter; each has a workaround in place.

## 1. Two message kinds for `generated/lean-kinds.json`

**Evidence.** Lean 4.36.0 prints "Tactic `assumption` failed" and "`show` tactic failed, pattern … is not definitionally equal to target …"; both are pinned in `chapters/04-the-proof-state/demos/AssumptionFails.lean` and `demos/ShowChecksTheGoal.lean`. `LeanKinds.classify` returns `""` for both, so no `check.toml` can write `expect = "error <kind>"` for them.

**What the chapter does now.** Both messages are pinned with `#guard_msgs`; the sidecars expect `sorry <name>` (error recovery closes the failed declaration with `sorry`). Neither is used in a `:::read-the-error` block.

**Request.** Probe rows `assumption-failed` (text prefix "Tactic `assumption` failed") and `show-failed` (text prefix "`show` tactic failed").

## 2. `intro` with several names makes an extra step in the states

**Evidence.** `generated/states/04-the-proof-state/demos/SwappedNames.json`: `intro hVerified hView` is step 1 (anchor `w1`), and step 2 has the tactic text `hView`, no anchor and no label. Chapter 05 has the same artefact (`generated/states/05-connectives/examples/EditCheck.json`, step 2 `hEditor`).

**What the chapter does now.** Worked examples that serve as a lab model write one name per `intro` line. Demos keep the several-name form where the error needs it.

**Request.** Fold the inner `intro` of a several-name `intro` into its parent step, as the `·` nodes are.

## 3. The pretty-printer width differs between `./prove` and the editor

**Evidence.** `Common.ppWidth` is 100; the editor and `lake env lean` use Lean's default of 120. A `#guard_msgs` docstring for an output wider than 100 columns therefore passes in one and fails in the other.

**What the chapter does now.** Every pinned output in `chapters/04-the-proof-state/demos/` stays under 100 columns, and each file was checked both ways (`./prove check` and `lake env lean`).

**Request.** Consider setting `format.width = 100` in the root `lakefile.toml` `leanOptions` (the architect's file), so that the editor (through `lake setup-file`) and the worker agree; or document the 100-column rule for builders.

## 4. Note: `goals_after` inside a bullet

`goals_after` at an anchor inside a `·` block counts the bullet's own goal list (for example `04-the-proof-state/demos/ApplyLeavesMiddle#m2` is 0 while another goal is still open outside the bullet). This matches the Infoview. Chapter 04 builders take "how many goals" COMMIT answers from anchors outside bullets. No change requested.

## Resolution of §1 (engine owner, 2026-12-01)

§1 resolved: `assumption-failed` ("Tactic `assumption` failed") and `show-failed` ("`show` tactic failed") are in `generated/lean-kinds.json`, each with a probe. §2 to §4 stay open.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§2:** **Resolved.** The binder steps of a several-name `intro` (and any binder identifier inside a step) fold into their parent step in `generated/states/` and in `./prove goals` (`Prove.stepperSteps`).
- **§3:** **Resolved by documentation.** `./prove` prints at 100 columns (`Common.ppWidth`); `tools/ARCHITECTURE.md` §7 now states the rule: keep pinned outputs under 100 columns. Setting `format.width` in the root `lakefile.toml` would force a full rebuild of every builder's tree mid-round; it is recorded there as the later fix.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
