<!-- SPDX-License-Identifier: MIT -->
# Engine architecture (`tools/`)

This file is the map of the `./prove` engine: its module boundaries, its process model, the
grading pipeline step by step, and who owns which file. The binding rules are AUTHORING §6, §7.5–§7.10,
§8 and §9 (today in `DECISIONS/AUTHORING.full-design.md`); this file says where each rule lives in code.

Status: **Phase 0 vertical slice, integrated** (§16.1 steps 3–5, 2026-11-29), **the chapter 05
engine requests and the features §16.1 schedules before chapters 00–04** (2026-11-30), **and the
features it schedules before chapters 06–12** (2026-12-01: `either` slots, `#guard` hidden checks,
`my-proofs` templates with `export` and `doctor --project`, systematic mutants with checks 11 and 17,
`./prove mutate`, the vacuity guard (`dev vacuity`), audit verdict files and graded answer files,
the skill checks of check 12, and lab data for the Mutation Arena and Spot the Plausible Proof; the
record is `DECISIONS/open-engine-06-12.md`). `lake build` succeeds with no warnings; `./prove check`
runs the whole §8.3 pipeline; `./prove dev selftest` passes every planted row (CLI rows on
`tools/selftest/course/`, the grader's attack corpus, the authoring lints on both planted courses and
the extractor golden cases). What is still a stub fails with `not implemented yet: …` and exit code 2
(`ai-check`, `deps`, `--sandbox`, library variants). `scripts/ci/check-all.sh` runs every local CI
step, including `dev labs --check` and the Truth Table and Quantifier Game cross-checks.

## 1. Package and libraries

`lakefile.toml` declares package `proveit` with no dependencies, four libraries (all with
`srcDir = "tools"`) and two executables.

| Target | Root | What it is |
|---|---|---|
| lib `Common` | `tools/Common.lean` | frozen data types, JSON schemas and pure rules shared by everyone |
| lib `Worker` | `tools/Worker.lean` | elaboration of one file per process, JSON out |
| lib `Grade` | `tools/Grade.lean` | Layer A grader checks |
| lib `Prove` | `tools/Prove.lean` | orchestrator and CLI |
| exe `prove` | `Prove.Main` | the learner and maintainer CLI (`./prove`, `lake exe prove`); `prove --grade` is the clean grading mode the CLI starts from its own binary |
| exe `prove-worker` | `Worker.Main` | the child process: elaboration mode and grading mode |

Imports only go downwards:

```
Common  <-  Worker
Common  <-  Grade
Common, Grade (Lint, Policy)  <-  Prove
Worker.Main  imports  Worker, Grade         (one binary, two modes)
Prove.Main   imports  Common, Worker, Grade, Prove
```

`Prove.Main` imports every library on purpose: Lake then relinks `prove` whenever any engine source
changes, and `Prove.ensureWorker` rebuilds `prove-worker` when it is missing or older than `prove`.

`defaultTargets` lists all six targets, so `lake build` compiles every module and runs every `#guard`
and build-time `#eval` test in `Common`.

## 2. Process model

```
prove (orchestrator, never elaborates learner code)
 |  text stage: check.toml, overlay, GAP markers, syntax lints            (in process)
 |  workspace  .prove-out/ws/<ID>-<pid>-<n>-<nanos>/
 |     Challenge.lean   reconstructed from the protected solution
 |     Graded.lean      learner file + appended fragments (hidden, probes)
 |
 |-- prove-worker Challenge.lean --out challenge.worker.json --olean Challenge.olean --module Challenge
 |        runs first; its .olean and JSON are read into memory ("pinned") before learner code runs
 |  policy input (registries, paths), hidden-fragment lessons: read now, before learner code runs
 |-- prove-worker Graded.lean    --out graded.worker.json    --olean Graded.olean    --module Graded --learner-end N
 |        [--deny-io in gates: an #eval that can reach IO, run_cmd/run_elab/run_meta/run_tac/by_elab,
 |         the term `unsafe`, `unsafe` declarations and code-replacing or elaborator attributes are
 |         refused before they run; --skip-io elsewhere: such #evals and commands are not run, and
 |         @[implemented_by]/@[extern] are dropped with a warning (Worker.EvalGuard)]
 |        elaborates in-process with info trees; enableInitializersExecution; fixed options;
 |        LEAN_BACKTRACE=0; writes one WorkerOutput JSON and the module's .olean
 |  pinned files compared and restored before and after the grader; a change fails check 7;
 |  any other file in the workspace, or a rewritten Challenge.lean/Graded.lean, fails check 6;
 |  where the worker also grades (not Linux) its digest is compared before and after
 |
 |-- /proc/<prove pid>/exe --grade grade.request.json --out -     (Linux; elsewhere prove-worker,
 |        digest-checked)  the CLEAN process: the prove binary itself, never enables initializers,
 |        loads both .olean files with importModules (loadExts := false), runs the clean-stage
 |        checks, prints the GradeReport on standard output. Its search path puts the toolchain
 |        first; it refuses to load a Challenge/Graded found outside the workspace or a graded import
 |        that is not a toolchain module (Grade.loadProblem?)
 |
 |  cli stage: policy (check 12) on graded.worker.json, Observed, verdict  (in process)
 v  output (§8.9), raw log .prove-out/<ID>.log
```

* **One file per worker process.** A crash, loop or memory blow-up kills only that check. The parent
  (`Prove.runWithTimeout`) enforces `timeout` from `check.toml` and kills the child; the heartbeat cap
  is passed as `--heartbeats`. On POSIX every child starts in its own process group (`setsid`) with
  its standard output and error redirected to temporary files by `/bin/sh`, and the group is killed
  when the child exits or at the deadline: a process that learner code starts can neither keep the
  check waiting on a pipe nor outlive it (red-team round 2). Windows keeps pipes.
* **What learner code can reach (red-team rounds 2 and 3).** Since round 3 the graded worker
  keeps compiled learner code from reaching `IO` (`Worker.EvalGuard`): `@[implemented_by]` and
  `@[extern]` are dropped (a warning; an error in gates), the term `unsafe` and `run_tac`/`by_elab`
  are refused, and an `#eval` is refused or skipped when its type or the code it reaches can do
  `IO` (`ioReach?`: an `unsafe` toolchain constant such as `unsafeBaseIO`, `IO.RealWorld`, or an
  `@[extern]` declaration of the file). `#guard`, `native_decide`, tactic configurations and
  `Lean.reduceBool` then only ever run the definitions as written. Learner elaborators (`elab`,
  `@[term_elab]`) need `import Lean`, which core items cannot add; gates refuse them anyway.
  Defence in depth, nothing the graded worker leaves on disk is trusted for the verdict: the clean grader is the running `prove` binary (`/proc/<pid>/exe`,
  which cannot be rewritten while it runs), the request is written after the worker ends and the
  report comes back on the grader's standard output, the registries and the hidden fragment's lessons are read before
  learner code runs, `sorry` and axioms come from the clean process (the worker's JSON can only
  add failures), a graded worker with a non-zero exit code counts as stopped, and a replaced
  `prove-worker` is named and deleted. A process started with `setsid` from learner code escapes
  the group kill; that stays Layer A's limit (§8.6), which `--sandbox` is for.
* **Why the grader is a separate process.** §8.3 step 6 needs a process in which no learner extension,
  attribute or initializer is active. The worker that elaborated `Graded.lean` has run learner
  compile-time code, so it cannot grade. `prove` itself could, but a kernel replay that loops would
  then hang the orchestrator, and importing Mathlib several times per item would sit in the parent's
  memory during `check --all`. The grading mode lives in the same binary as the worker because §6
  fixes two executables.
* **Workspaces never collide.** The folder name carries the item ID, the PID, a per-process counter and
  a monotonic nanosecond reading (`Common.wsFolderName`), so parallel checks of the same item, CI
  shards and several terminals never share a folder. A workspace is removed after the check unless
  `--keep` is given.
* **Math items.** The CLI runs both worker modes as `lake env <prove-worker> …` with `cwd = math/`, so
  `LEAN_PATH` sees Mathlib; `initSearchPath` reads `LEAN_PATH` in both modes. `GradeRequest.searchPath`
  is reserved for a later optimisation and is empty today.
* **Where the engine writes.** Only `<course root>/.prove-out/` (workspaces, logs, progress), `.lake/`,
  and the generated files the `dev` commands own (§8.1). With `--root <dir>` (fixture courses, the
  selftest) the scratch space is `<dir>/.prove-out/`.

## 3. Frozen contracts in `Common` (owner: engine architect)

Nobody edits `tools/Common/**` except the architect. A builder who needs a change writes a request in
section 9 below and works around it in their own files until it is merged.

| Module | Contents | Spec |
|---|---|---|
| `Common.Basic` | `ProveError`, exit codes, `notImplementedIO`/`notImplemented`, `Package`, axiom allow-lists, heartbeat cap, timeouts, `nameMatches`, `pad2` | §8.2, §7.8 |
| `Common.Text` | line splitting with newline normalisation, trimming, `blankCommentsAndStrings` (comments and strings to spaces, positions kept) | §7.6 |
| `Common.Regex` | a backtracking regex engine (Lean core has none) for the outcome grammar and the GAP regex cross-checks | §7.8 |
| `Common.Gap` | GAP marker scanners (checked against the §7.6 regexes), `scan`, `markersLeft`, `placeholdersOutside`, the overlay rule, `reconstructChallenge`, `-- @shipped` regions and `expectedStarter` | §7.6, §8.3 step 2 |
| `Common.Outcome` | the outcome grammar, `Observed`, `Outcome.satisfiedBy`, `Observed.describe` | §7.8 |
| `Common.CheckToml` | `CheckConfig`, the strict decoder on Lake's TOML parser, `allowedAxioms`, `allowedAxiomsFor` (`axioms_by_name`), `hypothesesOff` (the `hypotheses` table), `witnessApplies`, `importRoots`, `authoringProblems` | §7.8 |
| `Common.Id` | item IDs and lesson/chapter targets, the folder of each item kind | §7.1 |
| `Common.Paths` | `Layout` (every engine path; `statesFile`/`outFile` are `generated/{states,out}/<key>`, the key's `/` as folders), fact keys, solution mirror paths, workspace names, `findCourseRoot`, `resolveItem` | §6, §7.1, §7.2, §9.1, §9.2 |
| `Common.WorkerSchema` | `WorkerOutput` and its parts (`WMessage`, `WDecl`, `WTactic`, `TacticShape`, `WSyntaxNode`, `WConstant`, `WStep`, `WGoal`, `WEval`, `WPrediction`, `WCandidate`), the worker command line `WorkerCommand` | §8.4, §9.2, §7.13 |
| `Common.GradeSchema` | `CheckId` (the 19 checks of §8.5, numbered), `Finding`, `GradeRequest`, `GradeReport` | §8.5, §8.3 |
| `Common.Registry` | tactic and construct registry schemas (each entry with the `name` prose uses), `TacticPredicate.admits`, `PathList`, `availableOnEveryPath` | §3.7, §9.4 |
| `Common.Kinds` | `generated/lean-kinds.json` schema, `LeanKinds.classify`, `linterName?` | §9.3 |
| `Common.Normalize` | the §8.10 normaliser | §8.10 |
| `Common.FrontMatter` | the §7.3 restricted YAML subset | §7.3 |
| `Common.AxiomWalk` | `axiomsOf` (term walk, fail closed on a missing constant), `isNativeAxiom` | §8.5 check 9 |

Conventions every component follows:

* JSON keys are the Lean field names; every field is written; readers reject a document with a missing
  field. `Range` is `[line, col, endLine, endCol]`, lines 1-based, columns 0-based. `part` is `learner`
  for lines `1..learnerEndLine`, `appended` after.
* Every text a worker writes is normalised; every path between processes is absolute; every path in
  output and JSON for humans is relative to the course root, with `/`.
* Header names (`and_swap`) match declarations by suffix (`AndSwap.and_swap`), `Common.nameMatches`.
* `WorkerOutput.incomplete` lists collectors that are still stubs. The CLI must fail every verdict
  closed while it is non-empty ("engine incomplete: …").

## 4. The worker command line (frozen, `Common.WorkerCommand`)

```
prove-worker <file.lean> --out <json> [--module <Name>] [--olean <path>] [--learner-end <N>]
             [--heartbeats <N>] [--root <dir>] [--no-states] [--deny-io] [--skip-io]
             [--predict <model.json>]
prove-worker --grade <request.json> --out <report.json|->
prove        --grade <request.json> --out <report.json|->     (the same grading mode)
```

`--predict` (course files only, never a learner's graded file) runs the Tactic Predictor
candidates of a lab model (`Worker.Predict`) and fills `WorkerOutput.predictions`.

Exit code 0 when the JSON document was written (whatever the file's own errors), 2 on a worker failure.

## 5. Grading pipeline: steps mapped to functions

§8.3 steps:

| Step | Function | File | Status |
|---|---|---|---|
| 1 read `check.toml` | `Prove.loadHeader` → `CheckConfig.load` | Prove/Check.lean | working |
| 1 overlay and markers | `Prove.textChecks` → `Gap.overlay`, `Gap.scan`, `GapScan.markersLeft` | Prove/Check.lean | working |
| 2 challenge from the solution | `Gap.reconstructChallenge` (called by `Prove.writeWorkspace`) | Common/Gap.lean | working |
| 3 syntax lints | `Grade.lintFile` (called by `Prove.textChecks`); after elaboration `Grade.lintNodes` on the parser's nodes | Grade/Lint.lean | working |
| 4 workspace, `Graded.lean` | `Workspace.create`, `Prove.gradedText`, `Prove.appendedFragments` | Prove/Workspace.lean, Prove/Check.lean | working (hidden fragment; mutation probes later) |
| 5 elaborate both files | `Prove.elaborate` → `Prove.runWorker` → `Worker.run` (challenge first, pinned; `Worker.EvalGuard` in gates) | Prove/Check.lean, Worker/Run.lean, Worker/EvalGuard.lean | working |
| 6 clean constant read | `Prove.gradeClean` (lessons from `Prove.fragmentLessons`) → `Grade.runGrade` → `Grade.loadCtx` | Prove/Check.lean, Grade/Cli.lean, Grade/Env.lean | working |
| 7 `meta = "module"` | not started (lands before the `audit-tool` capstone) | — | later |
| 8 `--sandbox` | `Prove.cmdSandbox` | Prove/Sandbox.lean | stub |
| verdict | `Prove.observe`, `Outcome.satisfiedBy`, `Prove.render` | Prove/Verdict.lean | working |

§8.5 checks (`CheckId`, stage = where it runs):

| # | Check | Stage | Function | File | Status |
|---|---|---|---|---|---|
| 1 | overlay | text | `Gap.overlay` | Common/Gap.lean | working |
| 2 | markers | text | `GapScan.markersLeft` | Common/Gap.lean | working (`either` exemption in `Prove.Either`) |
| 3 | syntax lints | text, cli | `Grade.lintFile`, `Grade.lintNodes` | Grade/Lint.lean | working |
| 4 | builds | cli | first learner error in `Prove.observe` | Prove/Verdict.lean | working |
| 5 | imports | clean | `Grade.checkImports` | Grade/Imports.lean | working (ported) |
| 6 | kernel replay | clean | `Grade.checkReplay` | Grade/Replay.lean | working (per-constant attribution) |
| 7 | statement lock | clean | `Grade.checkStatements`, `Grade.lockOne` | Grade/Statement.lean | working (ported, strict) |
| 8 | definition bodies (E1) | clean | `Grade.checkDefBodies` | Grade/DefBody.lean | working (auxiliary theorems by type) |
| 9 | axioms | clean | `Grade.checkAxioms`, `Common.axiomsOf` | Grade/Axioms.lean | working (prints the allow-list; `axioms_by_name` gives one theorem its own) |
| 10 | forbidden constants | clean | `Grade.checkForbidden` | Grade/Forbid.lean | working |
| 11 | vocabulary | clean | `Grade.checkVocabulary` | Grade/Vocabulary.lean | working (`learner_defs` and `learner_statements` bodies; the implementation, mutants and objects are forbidden automatically) |
| 12 | tactic and construct policy | cli | `Grade.checkPolicy` (called by `Prove.cliChecks`, lines from `Prove.policedRanges`) | Grade/Policy.lean | working (an unregistered library constant is refused unless `search = true`; the skill checks `constructs_deny`, `constructs_deny_by_name`, `tactics_require`, `term_only`, `names_used`, `forbid_local` and `one_tactic` in `Grade.skillProblems`; a required tactic counts only if Lean ran it (`WTactic.ran`, from the InfoTree) outside `try`/`first`/`<|>`/`repeat`/`iterate`/`*_goals`) |
| 13 | hypotheses used | clean | `Grade.checkHypotheses` | Grade/Hypotheses.lean | working (advice; a gate with `--reference`; the `hypotheses` table exempts named theorems) |
| 14 | witnesses | clean | `Grade.checkWitnesses`, `Grade.appliesFindings` | Grade/Witness.lean | working (`witness_applies`: the proof's head constant is the named theorem) |
| 15 | kills | clean | `Grade.checkKills` | Grade/Witness.lean | working |
| 16 | hidden checks | clean | `Grade.checkHidden` | Grade/Witness.lean | working (remediation lesson on each failure, also on a `#guard_msgs` pin through `GradeRequest.lessonSpans`; an override the challenge records too, such as `T.ctorIdx`'s `@[implemented_by]`, is course text) |
| 17 | mutation | clean | `Grade.checkMutation` (plan: `Prove.planMutation`) | Grade/Mutation.lean, Prove/MutationRun.lean | working (hand mutants and killable systematic mutants; feedback names a systematic survivor only by the definition it touched; only `decide` finding the statement true for a mutant is a survivor, a probe that cannot apply the statement to an input is named as a shape problem) |
| 18 | `either` slots | cli | `Prove.Either` | Prove/Either.lean | working |
| 19 | library variants | cli | not started | — | later (before 42) |

Which clean checks an item runs is decided by `Prove.cleanChecks` from its `check.toml`.
`./prove check <ID> --reference` grades the protected solution with role `reference`, as
`check --all` does for every item.

### Generated data (`./prove goals --json`, `./prove dev facts`)

* **States (§9.2).** `Prove.statesDoc` turns a worker run into the document Proof Theater,
  `:::state`, `:::steps` and `:::tree` read: `Prove.stepperSteps` leaves out every `by` block and
  `·` bullet that holds other steps (their children show the same goals one at a time; inside a
  bullet the goal list is the focused goal, as the Infoview shows it), moves such a container's
  messages to its last child, renumbers steps per declaration, and replaces message indices by
  `{severity, text, range}`. `goals --json` writes it to `.prove-out/proof-states.json`;
  `dev facts` to `generated/states/<key>.json`.
* **Facts (§9.1).** `generated/facts/<shard>.json` is `{_comment, toolchain, mathlib, build_date,
  facts: {…}}`. Each file gives `<key>` (verdict, counts, `axioms` as the union list, `met`,
  `target`, `version_scoped`, advisory `seconds`) and `<key>#<anchor>` (`goals_after`, `cases`,
  `eval`). The site reads the `facts` table. `--only engine` runs `tools/selftest/course/` into
  `facts/engine.json`; `--root <course>` runs a fixture course into that course's `generated/`
  (the site fixture is regenerated this way by `site/test-fixtures/regen.mjs`). `lean-kinds.json`
  is always written to the engine checkout.
* **Outputs.** `generated/out/<key>.txt` is exactly what `./prove check` prints for the file
  (`Prove.renderText`) without its hints and raw-log lines: the one-line "elaborated:" summary,
  then every learner error and warning in full as `<file>:<line>:<col>: <severity>: <text>`, then
  the verdict (what `:::expected` and `:::read-the-error` show). A demo or example whose outcome is
  not `pass` prints "as expected: <outcome>"; a run of several files ends "N in starter state, M
  passed[, J as expected], K not met".
* **Facts per anchor** carry the anchor's `line` (`{{fact <key>#<anchor> line}}`).
* **Lab data (`./prove dev labs`, `Prove.Dev.Labs`).** Models live in `labs/models/<lab>/<key>.json`,
  data in `generated/labs/<lab>/<key>.json`. *Tactic Predictor*: the model names anchors of the
  course file `chapters/<key>.lean` and candidate tactics; the worker runs each candidate in the
  anchored step's own context with error recovery off (`Worker.Predict`) and records `progress`,
  `closed`, `error` or `no-change`, the goals after it and Lean's messages (the format
  `site/lib/labdata.mjs` checks). *Evaluation Stepper*: the model lists frames (and `stuck: true`
  on a step that must fail); the engine elaborates one `example … := rfl` per step after the
  model's source file, records Lean's message for each stuck step and the first frame's `#eval`
  value, and refuses a stepped function defined by well-founded recursion. Goal Tree and Proof
  Theater need nothing beyond `generated/states/`. The Stepper model is the site's format
  (`source` a repository path, `defs`, `open`, `traces` with `frames` and `stuck`); the engine
  elaborates every pair of every trace and every stuck claim. *Spot the Plausible Proof*
  (`plausibleData`): the model names the tags, the suspect lines and optional probes; the verdicts
  come from a run of the fixture with IO refused (Lean's messages, each theorem's axioms, each
  probe's output). *Mutation Arena* (`arenaData`): the model names a source file, the
  implementation, two or more candidate statements and optionally a hand-mutant folder; one
  reference run per statement (`Prove.runProbes`, as `./prove mutate`) decides it on the
  implementation and every mutant. *Tactic Predictor* models may set `mode` (`rewrite`,
  `territory`).
* **Graded TOML files (`Prove.Audit`).** `VERDICTS.toml` (audit items: a verdict and its evidence
  command per pull request) and `ANSWERS.toml` (read-the-state and predict items: one answer per
  question) are graded with the item's other files against the protected copy under `solutions/`;
  a wrong entry names the question and its lesson, never the answer.
* **Live links (`./prove live`, `Prove.LiveLink`, `Prove.Cmd.Live`).** lz-string `compressToBase64`
  and `liveSource` are ported from `site/lib/livelink.mjs`, byte for byte (a `#guard` pins the R5
  vector). `./prove dev gen` writes `generated/live.json`: the browser version of every Essentials
  Warm-up and Core exercise (its starter under an "ungraded" first line).
* **Lints in `dev gen` and `dev facts`.** `dev gen`: a `-- @shipped` region is for review and AI
  items, carries a `-- GAP` marker, and its body is taken from the starter (`Gap.expectedStarter`);
  every ```` ```text ```` fence of `CONCEPTS.md` and `HINTS.md` that quotes Lean output is a
  substring of a file under `generated/out/`. `dev facts`: no example or demo proves a locked gate
  or twin statement up to renaming and the order of hypotheses (`gateLeaks`; `-- @gate-leak-ok
  reason=…` marks an exception).

## 6. Ownership

| Builder | Owns | Must not edit |
|---|---|---|
| engine architect | `lakefile.toml`, `lean-toolchain`, `lake-manifest.json`, `tools/Common/**`, `tools/Common.lean`, this file | — |
| WORKER builder | `tools/Worker/**`, `tools/Worker.lean`, `tools/selftest/golden/**` | `Worker/Main.lean`'s `--grade` branch stays a one-line hand-off |
| GRADE builder | `tools/Grade/**`, `tools/Grade.lean` | — |
| CLI builder | `tools/Prove/**`, `tools/Prove.lean`, the registries (`generated/tactics.*.json`, `generated/constructs.*.json`, `generated/structural-kinds.json` and their generation), `generated/lean-kinds.json`, `generated/labs/**`, `generated/live.json`, `tools/selftest/README.md`, `tools/selftest/course/**` | — |

Since 2026-11-30 one **engine owner** holds all four rows and `scripts/**`; the rows stay as the
map of who touches what inside `tools/`.

Shared rules:

* Each builder adds selftest rows for their own checks as **new folders** under
  `tools/selftest/variants/` (one folder per row, see `tools/selftest/README.md`), so no two builders
  edit the same file. Planted course items beyond `05-01-ex1` are requested from the CLI builder, or
  added as new item folders that no one else touches.
* `tools/Common/**` changes go through section 9.
* If another agent's `lake build` holds the lock, wait and retry; never delete `.lake/`.
* Do not commit; the orchestrator commits.
* Engine budget (§16.1 step 5): the Phase 0 slice stays under 6,000 lines of Lean in `tools/`. The
  skeleton is about 5,000 lines including comments and tests, about 3,200 code lines without blank and
  comment lines. Builders keep stubs' doc comments short when they implement them, and count code
  lines when they report.

### First tasks per builder

Status 2026-11-29: the first tasks below are done; the integrator wired the CLI to the grader
(lessons, policed ranges, `--reference`), the selftest runner to both corpora, and the states and
facts writers to the site's formats.

* **WORKER**: implement `collectTactics` (with `TacticShape` and `indexedMajor`), `collectSyntaxNodes`,
  `collectConstants`, `collectEvals`; fix the four extractor gaps listed in `Worker/States.lean`; add
  the golden tests of §8.4 to `tools/selftest/golden/` (`rw` rules, `induction` alternatives,
  `generalizing`, bullets, `calc`, `sorry`, a failing tactic, one Mathlib file).
* **GRADE**: `lintFile` (check 3), `checkDefBodies` (E1, with auxiliary theorems compared by type),
  `checkWitnesses`, `checkKills`, `checkHidden`, `checkHypotheses`, `checkForbidden`, `checkPolicy`;
  per-constant attribution in `checkReplay`; selftest rows for each.
* **CLI**: `observe`, `render` (§8.9 wording from §8.6), `cliChecks` (load registries and path
  lists, run `Grade.checkPolicy`), try/finally around workspaces, multi-file items, the selftest
  runner (`cmdDevSelftest`), `doctor`, `path`, `next`, `hint`, `progress`, `goals --json`, `axioms`,
  `dev facts` (with `lean-kinds.json` from probe files), `dev gen` (including the
  "starter equals `reconstructChallenge(solution)`" lint), `dev tactics`, `dev constructs`.

## 7. Lean behaviours this design relies on (verified on 4.36.0, commit 611c117b)

Each was run during Phase 0; re-run them on a toolchain bump.

* `Lean.writeModule` on a non-module file writes one `.olean` that a fresh process loads with
  `importModules #[{module := `Graded}] {} (loadExts := false)` after adding the folder to the search
  path; `Kernel.Environment.replay` of its constants succeeds. (Spike, then the selftest variants.)
* `initialize IO.println …` in a file elaborated through `IO.processCommands` prints nothing.
* `processHeader … (mainModule := m)` plus `Environment.setMainModule` sets the module name used for
  private names and for the `.olean`.
* Message tags on this pin: unsolved goals is `Tactic.unsolvedGoals`; an unknown identifier is
  `lean.unknownIdentifier._namedError`; a failing `rfl` has no tag (anonymous). Kinds therefore need
  the text-prefix fallback of `KindRule`.
* `Lake.Toml.loadToml` links into an executable (`import Lake.Toml`) and runs in a build-time `#eval`.
* The statement lock catches a `local instance` hijack of `+` and an edited statement, and accepts an
  implicit binder with renamed variables; the axiom walk reports `sorryAx` and a learner `axiom`
  (selftest variants 01–06, run through the worker and grading modes).
* Red-team round 1 fixes (run on 4.36.0): `commandElabAttribute.addBuiltin` called after start-up and
  before `processHeader` adds a command elaborator that the new environment's table holds and that
  runs before the builtin one (`#eval` of an `IO` action refused, files not written; without the
  flag they are written); the `IO` world token is the opaque nonempty `IO.RealWorld`, so
  `(act : IO Unit) ()` does not elaborate; the commands `run_cmd`, `run_elab`, `run_meta` have the
  kinds `Lean.runCmd`, `Lean.runElab`, `Lean.runMeta`; a module loaded with `loadExts := false`
  still lists its `Lean.Compiler.implementedByAttr`, `Lean.externAttr` and `Lean.Compiler.CSimp.ext`
  entries in `moduleData.entries`; `«/-»`, `«"»` and `s!"{'"'}"` are ordinary tokens to Lean.
* Red-team round 2 (run on 4.36.0): a child spawned with `setsid := true` is its own process
  group, and `Child.kill` after `tryWait` has reaped it still kills the rest of the group (a
  background `sleep` died); a dedicated task blocked in `readToEnd` on a pipe that a grandchild
  holds keeps the process from exiting, even through `IO.Process.exit` (30 s with `sleep 30`), so
  the CLI redirects worker output to files instead; with `loadExts := false`, `isProtected`,
  `isNoncomputable` and `getReducibilityStatusCore` still answer from the imported entries
  (`@[irreducible]`, `noncomputable`, `protected` and a well-founded definition checked);
  `unsafeIO` behind `@[implemented_by]` runs during elaboration when a `#guard` evaluates the
  definition, with `Init` only (it replaced `prove-worker` in an isolated engine copy); `lake
  build` does not restore a replaced executable whose trace is unchanged (so the CLI deletes it);
  `Name.toString` of `` `A.b.str "<missing>" `` is `A.b.«<missing>»`; parse errors such as
  "expected token" and "unknown tactic" are untagged messages at a single position.
* Red-team round 3 (run on 4.36.0): `#eval unsafeBaseIO act.toBaseIO` has the pure type
  `Except IO.Error Unit` and the builtin `#eval` runs it (it compiles `_eval` as unsafe); a
  pure-typed `#eval` of a definition whose `@[implemented_by]` target calls `unsafeIO` runs that
  `IO`; the term `unsafe (e)` elaborates to an auxiliary `implemented_by` definition, and a
  `#guard` of a definition using it runs its `IO` (each payload `IO.Process.exit 3` exits a worker
  run without the guard and is stopped with it); `Tactic.tacticElabAttribute.addBuiltin` and
  `Term.termElabAttribute.addBuiltin` added before the header run before the builtin elaborators,
  and a tactic elaborator that throws an error makes Lean try the next one (so the `run_tac`
  guard logs the error and closes the goals instead); `findOLean` resolves a module through the
  first search-path entry that holds its root package (`Init`, `Std`), so a workspace listed
  before the toolchain could supply `Std/Evil.olean`; inside `namespace A.Hidden` with `open A`,
  a learner's `A.False` takes precedence over the root `False`, and the worker's `constants` list
  records that the appended identifier resolved to `A.False`.
* Pitfalls met while writing the skeleton: `meta`, `module` and `generalizing` are keywords (fields are
  `metaMode`, `moduleName`, `«generalizing»`); `/-` inside a doc comment opens a nested comment;
  `(← x)` inside `a && (← x)` runs before the `if`, so guard file reads with nested `if`s; structure
  instance fields continued on a new line must not start left of the first field.

## 8. Known gaps and decisions still open

* **Engine budget.** `tools/` holds about 9,200 lines of engine Lean (roots included; about 8,000
  without blank and `--` comment lines) after the red-team round 3 fixes; the §16.1 step 5 limit is 6,000 "lines of Lean". The registry probes (about 740) and the selftest fixtures are
  data. Decision for the owner: count code lines, or trim.
* **Compile-time I/O outside gates.** §7.9 makes `#eval` with `IO`, `@[implemented_by]` and
  `unsafe` warnings in ordinary exercises; since red-team round 3 the worker does not run such
  code there either (section 2). Items that import `Lean` (`meta` items) can define elaborators,
  whose code runs with `IO` while the file is elaborated; that stays the documented limit of
  §8.6, with the clean grader's import and workspace checks behind it. A process
  that learner code starts with `setsid` escapes the group kill and could still rewrite workspace
  files while the clean process runs; §8.6 and §8.7 document this as Layer A's limit, which
  `--sandbox` (a stub) is for. On Windows the pipes and the missing process groups keep the
  round-1 behaviour (a grandchild holding the pipe can delay the end of a check).
* **Unscheduled syntax.** `abbrev` (allowed in helpers by §7.6), leading-dot names (`.inr`) and
  `<|` have no row in §4.3, so check 12 refuses them ("not part of the course yet", with the source
  quoted; a leading-dot name is told the constant it resolved to); a schedule decision is needed.
  Term `have` and `suffices` count as introduced with the tactics of the same keyword (04-04,
  `Grade.termFormTactic`); `(· …)`, `open`, `protected`, `section`, `variable` and term `let` are
  registered at their §4.3 lessons, and `@[simp]`/`@[grind]` by attribute name (10-01, 10-03;
  always allowed inside a `helpers` region, §7.6). The Essentials path skips 01-06 and 02-06, so
  at 05-06 `protected`, `section`, `variable` and term `let` are still refused there, and the
  message names the paths that skip them. The classical-axiom message names `by_cases` and friends
  but no lesson (the clean process has no registry).
* **Challenge reconstruction rule.** `reconstructChallenge` keeps a declaration's header up to the
  first line ending with `:=` or `:= by` and replaces the rest of the region with `sorry -- GAP`. A
  definition gap written with equation-compiler alternatives (`def f : Nat → Nat` then `| 0 => …`) has
  no such line and is reported as an authoring error. Authors write `:= fun | … ` or `:= match … with`
  instead, or the rule is extended through section 9.
* **Message kinds** are read from the engine checkout's `generated/lean-kinds.json` (toolchain facts),
  also for fixture courses; `dev facts --root <course>` writes them there too. Since 2026-11-30 the
  probes include `anonymous-constructor`, `function-expected`, `rcases-failed` and `apply-failed`.
* **Construct registry coverage.** About 100 construct tokens from 01-06 on are not registered yet
  (`./prove dev constructs --check` lists them), among them `+` and `<`; a learner who writes one
  fails check 12 with "unknown to the course registry". Chapter 05's planted gate uses none. Since
  2026-11-30 an unregistered **library constant** in a learner line fails too ("not introduced in
  the course yet"), unless the item sets `search = true`; constants the file itself added (the
  worker's `WConstant.inFile`, read from the environment, never from a name prefix: a learner
  `theorem _root_.Classical` once exempted every `Classical.*` lemma) and the constant behind a
  numeric projection (`(e).1`) are exempt. Every chapter 05 reference passes;
  later chapters need their constants registered (the schedule seeds, integrator).
* **Lesson fences and the gate-leak lint.** `gateLeaks` reads elaborated examples and demos; a
  theorem written only in a lesson's `lean` fence is not elaborated, so it is not covered.
* **Per-lens times in a README** (open-05-readme-times) are computed by the site from rendered
  lessons; the engine has nothing to render them from until the site writes them out.
* **Comparator** (`--sandbox`, CI) is not started; the challenge format (`theorem n : S := by sorry`)
  already matches comparator's. The CI job exists, non-blocking (owner ruling 6).
* **`check --all` sharding** by chapter and the math package job land with the chapters.
* **Proof Theater, own file.** `goals --json` carries no source text, so a learner's file shows
  tactics without the source pane.
* Hostnames are not normalised (§8.10 lists them); no engine output contains one today.

## 9. Change requests to `Common`

Add a dated entry: who, which module, what change, why. The architect merges or answers here.

* 2026-11-30, engine owner (chapter 05 requests), merged; every caller updated, `lake build` and
  `./prove dev selftest` green:
  * `Common.CheckToml`: keys `axioms_by_name` (inline table of `standard`/`constructive` per locked
    or kills theorem), `witness_applies` (witness → locked theorem) and the table form of
    `hypotheses` (`{ off = [...], reason = "…" }`); `allowedAxiomsFor`, `hypothesesOff`,
    `hypothesesChecked`; authoring problems for names that are not in `locked`/`witness`. Why:
    Gate 05 needs constructive and classical laws in one item; `05-ai2` keeps one theorem's
    hypothesis unused as evidence; a witness proved by `decide` showed nothing about the theorem.
  * `Common.GradeSchema` (version 2): `GradeRequest.axiomsByName`, `hypothesesOff`,
    `witnessApplies`, `lessonSpans`. Why: the same three keys, and remediation lessons for hidden
    `#guard_msgs` pins.
  * `Common.Gap`: `GapRegion.shipped` (an open marker ending `-- @shipped`), `reconstructWith`,
    `expectedStarter`. Why: a review ships the teammate's flawed proof in the region the learner
    edits, and `dev gen --check` blocked chapter 05.
  * `Common.WorkerSchema` (version 2): `WorkerArgs.predict` (`--predict`), `WorkerOutput.predictions`
    with `WPrediction`/`WCandidate`. Why: Tactic Predictor data, run by the worker in the anchored
    step's context.
  * `Common.Registry`: `TacticEntry.name`, `ConstructEntry.name` (optional, the name prose uses).
    Why: the site keys `{{tactic …}}` and `{{name …}}` by name; the registries had only ids.

* 2026-11-29, integrator, `Common.Paths`: `statesFile` writes `generated/states/<key>.json` with the
  key's `/` as folders (it flattened them to `__` before), and `outFile` was added for
  `generated/out/<key>.txt`. Why: §9.1 and §9.2 name the files by key, and the site reads them that
  way. Merged by the integrator (no other caller).
* 2026-11-29, grader fixer (red-team round 2), merged by the grader fixer; every caller updated,
  `lake build` and `./prove dev selftest` green:
  * `Common.WorkerSchema`: `WorkerArgs.skipIO` (`--skip-io`). Why: an exercise `#eval` with `IO`
    replaced the grader binary and forged the worker's output; §7.9 makes it a warning outside
    gates, so it is skipped with a warning there instead of refused.
  * `Common.Gap`: the overlay names a line added or removed outside the gaps ("line 19 is an extra
    blank line", "a blank line is missing after line 17", "line 1 adds `import Lean`"), quotes the
    first non-blank missing line at the end of a file, and never prints empty backticks. Why: the
    positional comparison blamed the next GAP marker and quoted the license line.
  * `Common.Paths`: exercise folders are chosen like chapter folders (the one with a solution
    mirror wins) and `ItemFiles.copies` lists the others for an advice line. Why: a learner's
    `01-ex1-AndSwap-old` sorted first and the check stopped with "course problem".
* 2026-11-29, grader fixer (red-team round 1), merged by the grader fixer; every caller updated,
  `lake build` and `./prove dev selftest` green:
  * `Common.Text`: the blanker lexes `«…»` identifiers as code and the `{…}` parts of interpolated
    strings (`s!"…"`, `m!`, `f!`, `dbg_trace`, `throwError`) as code; `closesEverything` reports
    whether a prefix leaves a comment, string, `«` or interpolation open. Why: `«/-»`, `«"»` and
    `s!"{'"'}"` hid banned lines from check 3.
  * `Common.Gap`: the overlay ignores blank lines at the end of the file (like line endings) and
    says when only trailing spaces or indentation differ, or the file ends early. Why: an editor's
    final newline failed correct gates with "you edited line 38" on a 37-line file.
  * `Common.Paths`: dot-files are never learner files; with several `NN-` chapter folders the one
    with a solution mirror is chosen, else `resolveItem` names them. Why: `.#A.lean` lock files and
    a `05-backup` copy stopped grading with "course problem".
  * `Common.WorkerSchema`: `WorkerArgs.denyIO` (`--deny-io`). Why: §7.9 refuses `#eval` with `IO`
    in gates; a text lint cannot see an action defined on another line.
