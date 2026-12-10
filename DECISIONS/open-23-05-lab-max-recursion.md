<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-23-05 A Tactic Predictor candidate that hits max recursion stops the lab run

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open, not blocking (the lesson works around it). Recorded 2026-12-02 by the 23-05 lesson builder. Owner: engine owner (`Prove.Dev.Labs`).

## Evidence

`labs/models/tactic-predictor/23-bits/examples/DeciderTerritory.json`, anchor `t3` (`hook_approves : canAfford 100 (2 ^ 64 - 1) 2 = true`, the file's own step `decide +kernel`). With `"decide"` among the candidates, `./prove dev labs 23-bits/examples/DeciderTerritory` printed

```text
problem: chapters/23-bits/examples/DeciderTerritory.lean: the worker failed: prove-worker: maximum recursion depth has been reached
```

and wrote no data. Without `"decide"` at `t3` the same run writes every anchor (`t3`: `decide +kernel` closed, `omega` error, `bv_decide` error). Plain `decide` on the same claim is an ordinary first error in a file (`demos/DecideOnPow.lean`, `expect = "error max-recursion"`, met), so the exception is the lab runner's: a maximum-recursion exception is a runtime exception, which a plain `try … catch` in `TacticM` does not catch (it needs the runtime-exception variant), so it escapes the candidate run.

## What the chapter does now

`t3` offers `decide +kernel`, `omega` and `bv_decide` only. The lab's body text says plain `decide` is left out at the third goal and that REASON shows what it does there; REASON's `:::read-the-error 23-bits/demos/DecideOnPow` does.

## Request

Catch runtime exceptions (maximum recursion, and the heartbeat limit) per candidate in the Tactic Predictor runner and record them as an `error` result with the message text, like any other failed candidate. Selftest row: a territory anchor whose candidate `decide` hits max recursion.

## Restore step

Add `"decide"` back as the first candidate of `t3` in the model, rerun `./prove dev labs 23-bits/examples/DeciderTerritory`, and drop the sentence about the omission from the LAB body of `chapters/23-bits/lessons/05-what-each-decider-trusts.md`.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved in `tools/Worker/Predict.lean`: a candidate's runtime exception (maximum recursion, heartbeats) is caught and recorded as `error` with Lean's message; `dev labs` goes on with the next candidate.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (`Worker.Predict` records the exception as the candidate's error). No engine item open.
