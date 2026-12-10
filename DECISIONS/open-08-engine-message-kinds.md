<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-08 Message kinds chapter 08 quotes that `generated/lean-kinds.json` does not have

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (engine owner). Not blocking: each message is pinned today under `#guard_msgs` and quoted through the demo's `lean` fence. Recorded 2026-12-01 by the chapter 08 lead.

## Evidence

`lake env lean` on the chapter 08 demos (Lean 4.36.0, commit `611c117b`), and `./prove dev facts --only 08`, which reads `generated/lean-kinds.json`. A demo sidecar `expect = "error <kind>"` needs a kind from that file (`Common/Outcome.lean`: "`error` needs a message kind"); an unclassified first error has kind `""` and no outcome matches it, so these demos cannot back a `:::read-the-error` block yet.

| Message (start of text) | Demo | Proposed kind |
|---|---|---|
| ``The `induction` tactic does not support the type `NestedInduction.Rose` because it is a nested inductive type`` | `chapters/08-induction/demos/NestedInduction.lean` | `induction-nested` |
| ``Invalid rewrite argument: Expected an equality or iff proof or definition name, but `ihl` is a value of type`` | `chapters/08-induction/demos/ShiftedNames.lean` (also 07's `RwInvalidArgument.lean`) | `rewrite-invalid-argument` |
| ``Invalid alternative name `suc`: Expected `succ` `` | `chapters/08-induction/demos/InductionAlternatives.lean` | `invalid-alternative` |
| ``Alternative `zero` has not been provided`` | `chapters/08-induction/demos/InductionAlternatives.lean` | `alternative-missing` |
| ``Tactic `clear` failed: variable 'h' depends on 'acc'`` | `chapters/08-induction/demos/ClearDependent.lean` | `clear-failed` |
| ``Failed to rewrite using equation theorems for `pairs` `` | spike only (plain `rw [pairs]` on `pairs (x :: rest)`, lesson 08-05) | `rewrite-equations-failed` |

## What the chapter does now

Each of these demos pins its message with `#guard_msgs` and its sidecar expects the `sorry` that Lean adds after the error. Lessons quote the message through the demo's `lean` fence (as 05 quotes `#print Or`), never as a `:::read-the-error` block. Each lesson's `:::read-the-error` uses a demo whose first error has a kind already: `StepByRfl` (`rfl-failed`, 08-01), `OmegaBeforeUnfold` (`omega-failed`, 08-02), `OneChildForgotten` (`unsolved-goals`, 08-03), `LoopStuck` (`omega-failed`, 08-04), `JumpBackStuck` (`omega-failed`, 08-05), `EvNoDecide` (`failed-to-synthesize`, 08-06).

## Request

Probes in `tools/registry/core/Kinds.lean` and rows in `generated/lean-kinds.json` for the six kinds above. When they land, the chapter adds an error-expecting twin of `NestedInduction` and `ShiftedNames` (08-03 may then switch its `:::read-the-error` to the nested-induction refusal) and keeps the `#guard_msgs` versions for the fences.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved.** Kinds `induction-nested`, `rewrite-invalid-argument`, `invalid-alternative`, `alternative-missing`, `clear-failed` and `rewrite-equations-failed` are in `generated/lean-kinds.json`, each with a probe.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
