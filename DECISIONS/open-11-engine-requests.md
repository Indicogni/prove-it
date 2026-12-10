<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-11 Engine and site requests from the chapter 11 lead

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (engine owner: §1; site owner: §2; integrator: §3). Not blocking: each item has a workaround in place. Recorded 2026-12-01 by the chapter 11 lead. Site requests resolved 2026-12-01 by the site owner (2; a note under each).

## 1. Message kinds for four messages chapter 11 quotes

**Evidence.** `generated/lean-kinds.json` has no kind for these messages, so a demo cannot declare `expect = "error <kind>"` for them and they cannot feed `:::read-the-error`. Each was produced on the pin in `chapters/11-stuck/demos/`:

| Message starts with | Demo (pinned with `#guard_msgs`) | Proposed kind |
|---|---|---|
| `` `exact?` could not close the goal`` | `SearchFails` | `exact-search-failed` |
| `maximum recursion depth has been reached` (bare, from `decide`), and `` Tactic `simp` failed with a nested error:`` followed by it | `RaisedLimit`, `LoopLimits` | `max-recursion` (match the bare text, and the nested text after the `simp` prefix) |
| `` `simp` failed: maximum number of steps exceeded`` | seen with `maxRecDepth 200000` in a scratch file; not pinned (a stack-depth risk in the worker) | `simp-max-steps` |
| `(deterministic) timeout at` | `HeartbeatBudget` (inside the `simp` nested error) | `heartbeat-timeout` |

**Workaround.** Each message is pinned with `#guard_msgs` and the demo passes; lessons quote the pinned block in a `lean` fence. Every `:::read-the-error` in chapter 11 uses a known kind: `omega-failed` (`RefundStuck`, `TrackerStuck`), `decide-failed` (`RefundBoxed`), `unknown-constant` (`WrongGuess`), `app-type-mismatch` (`PlanMismatch`), `unknown-identifier` (`DaggerUnknown`).

**Request.** Add probes for the four kinds to `tools/registry/core/Kinds.lean`. Note for the outcome grammar: `timeout` is today set only by the wall-clock limit (`Prove/Check.lean`); a heartbeat timeout is an ordinary first error, so a kind is the way to name it.

## 2. Proof Theater on a file with several failed declarations

**Evidence.** `chapters/11-stuck/demos/FourStuck.lean`, the 11-01 lab model, has four theorems, each failing at its last `omega` (anchors `a3`, `b2`, `c4`, `d1`; `generated/facts/11.json`: `errors` 4). The first theorem fails inside a `·` bullet, so the open request `DECISIONS/open-00-proof-theater-failed-decl.md` applies: the theater may print "no goals left" after a failed case.

**Workaround.** The 11-01 LAB caption and text say that each of the four proofs stops at a failed step and that a later frame showing no goals does not mean the theorem was proved; REASON shows the four stuck states with `:::state …@a3 before` (and `b2`, `c4`, `d1`).

**Request.** As in `open-00-proof-theater-failed-decl.md`: mark a declaration with a failed step in every later frame of that declaration, and start each declaration's frames with its name.

**Site owner, 2026-12-01: resolved.** As `open-00-proof-theater-failed-decl.md`. Each declaration's frames start with its name (the Start frame and the counter), the static view lists every declaration's steps under its name, and the lab names how many declarations the file has.

## 3. Figure numbers

Chapter 11 takes the block I1100 to I1109 for new concept figures, following chapters 01 (I191 to I199) and 03 (I300 to I309), so that parallel chapter leads do not pick the same numbers. Registered now, in `chapters/11-stuck/figures/figures.json` and the lesson rows of `chapter.json`: I1101 (11-02, sample, box and refutation), I1102 (11-04, a top-down plan), I1103 (11-05, reachable states inside the invariant). `node scripts/ci/split-check.mjs` reports no chapter 11 inconsistency.

## Fixer round 1: a message kind for the recursion limit (engine owner)

**Evidence.** `generated/lean-kinds.json` has no kind for "maximum recursion depth has been reached", so a demo whose first error is that message cannot declare `expect = "error <kind>"`, and a lesson cannot show it with `{{output}}` or `:::expected`. The reviewers asked lesson 11-06 to show pinned messages through `{{output}}`/`:::expected` instead of raw `#guard_msgs` fences.

**What the chapter does now.** The `show` and `omega` failures of 11-06 moved to `{{output}}` (new demos `RestateTarget`, `RestateWrong`, `TicketStuck`, `SlotStuck`). The recursion-limit messages (`demos/LoopLimits.lean`, `demos/RaisedLimit.lean`) and the heartbeat message (`demos/HeartbeatBudget.lean`, now in a `:::deeper` fold) are still verbatim `#guard_msgs` fences, which the build checks against the committed files.

**Request.** Add a kind `max-recursion` (and `max-heartbeats` for "(deterministic) timeout … maximum number of heartbeats") to the probes; then 11-06 can move to `{{output}}`.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **§1, fixer:** **Resolved.** Kinds `exact-search-failed`, `max-recursion`, `simp-max-steps` and `max-heartbeats` ("(deterministic) timeout", tag `runtime.maxHeartbeats`; this is the request's `heartbeat-timeout`: one message, one kind) are in `generated/lean-kinds.json`.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
