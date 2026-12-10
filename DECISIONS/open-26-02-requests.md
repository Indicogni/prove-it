<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-26-02 Requests from the 26-02 builder

Status: engine side triaged 2026-12-08, engine requests resolved or deferred with a reason (Mastery pre-flight, 2026-12-08) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner: §1, §2, §3). None is blocking: each section names the workaround the lesson ships with. Recorded 2026-12-01 by the 26-02 builder.

## 1. `#eval` guard flags a `match` on an enum as I/O (engine)

**Evidence.** `./prove check 26-02-ex1` prints, for the starter's line `#eval check withRegrant allActs twoLeaders start 50`: "this `#eval` was not run while your file was checked: it runs `getObjTagNat`, which can do `IO` …". Probing on a scratch copy: `#eval (Act.grant : Act)`, `#eval twoLeaders start` and `#eval decide (start ∈ [start])` are not flagged; `#eval withRegrant start Act.grant`, `#eval successors …` and `#eval bfs …` are. Every function that matches on the enum `Act` reaches `getObjTagNat` through compiled code, and `Worker.ioReach?` (`tools/Worker/EvalGuard.lean`) treats that toolchain constant as I/O.

**What the chapter does now.** The `#eval` stays in the Warm-up's starter: the learner reads its output in the editor, and the README says that the course's checker does not run that line. The warning does not change the verdict.

**Request.** Allow `getObjTagNat` (and the other constructor-tag primitives the compiler uses for enum matches) in `ioReach?`, so that a pure `#eval` of a model checker runs and prints in `./prove check`.

## 2. A learner's `match` can reuse a matcher of a derived instance (engine)

**Evidence.** In `26-02-ex2`, a reference `next` written `match a with | Act.grant => … | Act.deliver => … | Act.release => … | Act.drop => …` failed check 11 with "`next` uses `RulesAndCode.instReprAct.repr.match_1`, a definition the exercise supplies that its vocabulary does not include". Lean shares one auxiliary matcher between matches of the same shape, so the learner's `match` uses the one generated for `deriving Repr` on `Act`.

**What the chapter does now.** `exercises/02-ex2-rules-and-code-agree/check.toml` lists `RulesAndCode.instReprAct.repr.match_1` in `vocabulary` (with `Nat`). A learner who orders the cases differently gets a matcher of their own, which check 11 accepts.

**Request.** Treat auxiliary matchers (`*.match_<n>`) reached from a learner definition as part of that definition for check 11, whoever generated them first.

## 3. `#eval` output for terminal-only learners (engine, not blocking)

**Evidence.** `26-02-st` asks the learner to read `demos/TeammateRun.lean`, one `#eval` per prefix of a run. `./prove check <file>` prints only the verdict, so the values appear only in the editor (and in `generated/facts/26.json`, which learners do not read).

**What the chapter does now.** The README sends the learner to the editor's Infoview, as 08-04-st sends them to `./prove goals`.

**Request.** A way to print a file's `#eval` results from the terminal, for example `./prove goals <file>` listing `#eval` lines with their output, or `./prove check <file> --evals`.

## Engine owner resolution (branch fixes, 2026-12-02)

- §1: `getObjTagNat` (the constructor-tag read of compiled enum matches) no longer counts as I/O in the `#eval` guard; `./prove check 26-02-ex1` runs the starter's `#eval`. Applied: the README sentence about the warning is gone.
- §2: resolved with open-25-ai1-match-aux (the matcher entry left the vocabulary).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §1 and §2 done. §3 (`#eval` results printed in the terminal): **deferred, later**. Reason: the editor and `./prove live` show them; a `--evals` flag is wording work for the consolidation pass.
