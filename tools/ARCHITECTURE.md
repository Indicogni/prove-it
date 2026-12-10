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
record is `DECISIONS/open-engine-06-12.md`), **and the checkpoint, drill and capstone commands with
the spine's engine requests** (2026-12-01, round 2: `Prove.Sets`, part IDs, `--reference` on answer
and verdict files, reading-only introductions, the `survives` outcome; the record is the "Engine owner
resolution" section of each `DECISIONS/open-*.md` file and `AUDIT-LOG/engine.md`), **and the features
§16.1 schedules for the branches and Mastery** (2026-12-01, round 3, `DECISIONS/open-engine-branches.md`:
the math package through `LEAN_PATH` with its registries, `./prove ai-check --against`, `./prove deps` and
Blueprint Viewer data, `./prove dev names` and Name Forge data, library variants (`libs`, check 19),
and the `meta = "same-file"` and `meta = "module"` modes). `lake build` succeeds with no warnings; `./prove check`
runs the whole §8.3 pipeline; `./prove dev selftest` passes every planted row (CLI rows on
`tools/selftest/course/`, the grader's attack corpus, the authoring lints on both planted courses and
the extractor golden cases). What is still a stub fails with `not implemented yet: …` and exit code 2
(`--sandbox`, `dev facts --env`). `scripts/ci/check-all.sh` runs every local CI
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
* **Math items.** `Prove.mathLeanPath` runs `lake env printenv LEAN_PATH` once per process inside the
  engine checkout's `math/` (also for a fixture course given with `--root`, as `lean-kinds.json` comes
  from the engine checkout) and `Prove.pkgEnv` passes it to every worker and to the clean grader;
  `initSearchPath` reads `LEAN_PATH` in both modes. Without Mathlib's build (`math/.lake/packages/
  mathlib/.lake/build/lib/lean/Mathlib.olean`) a math item stops with "setup problem: the math package
  is not set up; run `cd math && lake exe cache get` once". Measured on the pin: a worker with narrow
  Mathlib imports holds about 1.9 GB resident, with `import Mathlib` about 7.4 GB (mostly mapped
  `.olean` files), and starts in under 3 s; a whole check of such an item peaks at about 7.4 GB in
  one process (`/usr/bin/time -v ./prove check 30-01-ex1`, 2026-12-09; the figure `START.md` and
  lesson 00-05 publish); so a run with math items checks at most
  `PROVE_MATH_JOBS` (default 2) items at a time instead of 4. Check 12 reads `tactics.math.json` and
  `constructs.math.json` beside the core registries; an entry of one form in both (`ext`, `split`) is
  available on a path when either entry introduces it there. `GradeRequest.searchPath` is still empty.
* **Compiled course modules (`libs/`).** A library variant (check 19) or a `meta = "module"` item's
  own modules are compiled by the worker into `<workspace>/libs/` (`Prove.compileLib`, module `A.B` at
  `libs/A/B.olean`) before the challenge, put on the workers' and the grader's `LEAN_PATH`, pinned like
  the challenge's files, and named in `GradeRequest.libModules`: the one kind of import the clean
  grader accepts from inside the workspace (`Grade.loadProblem?`). Check 5 allows them, and check 12
  treats their declarations as supplied (`PolicyInput.localNames`).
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
| `Common.Id` | item IDs and lesson/chapter targets, the folder of each item kind; `ItemKind.part` for a part of a checkpoint, drill or capstone (`CP1-spec`, `CP1-spec-twin`, `CP2-st1`, `D1-software`, `capstone-essentials-sort`), a rep (`rep-04`, `.part "rep" "04"`, `ItemId.isRep`) and `Target.set` (`CP1`, `D1`) | §7.1 |
| `Common.Paths` | `Layout` (every engine path; `statesFile`/`outFile` are `generated/{states,out}/<key>`, the key's `/` as folders), fact keys, solution mirror paths, workspace names, `findCourseRoot`, `resolveItem` (with `setDir?` and `partDir` for parts: `checkpoints/CP<n>-*`, `capstones/<name>` (the longest name with a folder), `drills/mastery/D<n>` of the package whose drill folder holds the part's `check.toml` (a drill's math variant sits under `math/`), `drills/reps/NN-*` of either package for `rep-NN`; `st<k>` is `states/<k>-…`, a last word `twin` is the `twin/` folder) | §6, §7.1, §7.2, §9.1, §9.2 |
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
| 7 `meta = "module"` | `Prove.itemModules`, `Prove.moduleDeps` (each file is graded with the item modules it imports compiled first), `Prove.moduleFixtures` (check 16: `solutions/<item>/fixtures/*.lean` run in a worker with initializers enabled, once no file is in its starter state; `Prove.stripPins` blanks each `/-- … -/ #guard_msgs in` first and the engine compares the guarded command's messages with the pin from outside, so learner code neither reads the pins nor takes over `#guard_msgs`) | Prove/Check.lean | working |
| 8 `--sandbox` | `Prove.cmdSandbox` | Prove/Sandbox.lean | stub |
| verdict | `Prove.observe`, `Outcome.satisfiedBy`, `Prove.render` | Prove/Verdict.lean | working |
| sets | `Prove.cmdCheckSet` (`--checkpoint N [--twin] [--start]`, `--drill N [--twin]`, `--capstone <name>`, or the set's ID or folder): `setJobs` (every part; a checkpoint's plain files too), `runJobs`, the set's rule (every part, with a checkpoint's `software` and `math` parts as alternatives, one of them required (open-CP4-requests §1); one variant of a drill; a capstone's `capstone.toml`, `required` and `one_of`; a `capstone.toml` elsewhere is ignored), over the parts the learner's folder holds and every part the protected mirror holds (`mirrorParts`: a mirror folder with a `.lean` file that has no `.check.toml` sidecar, or an answers or verdicts file; `states/<k>-…` is `st<k>`), so a part whose folder is gone is missing, never left out of the rule (exit 1); `dev gen` checks that every mirror part has a part folder; progress for each part and the set | Prove/Sets.lean, Prove/Check.lean | working |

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
| 12 | tactic and construct policy | cli | `Grade.checkPolicy` (called by `Prove.cliChecks`, lines from `Prove.policedRanges`) | Grade/Policy.lean | working (an unregistered library constant is refused unless `search = true`; the skill checks `constructs_deny`, `constructs_deny_by_name`, `tactics_require`, `term_only`, `names_used`, `forbid_local` and `one_tactic` in `Grade.skillProblems`; a required tactic counts only if Lean ran it (`WTactic.ran`, from the InfoTree) outside `try`/`first`/`<|>`/`repeat`/`iterate`; `constructs_deny` may name a library constant; `tactics_deny`/`tactics_deny_by_name` also refuse the config variants of a denied form (`decide` denies `decide +kernel`, a denied `simp` leaves `simp only`); `constructs_deny_reason` follows the last denied line; a refused `split` or `simpa` names the route available on every path, `Grade.tacticAlternative`, open-12-split-simpa-paths) |
| 13 | hypotheses used | clean | `Grade.checkHypotheses` | Grade/Hypotheses.lean | working (advice; a gate with `--reference`; the `hypotheses` table exempts named theorems) |
| 14 | witnesses | clean | `Grade.checkWitnesses`, `Grade.appliesFindings` | Grade/Witness.lean | working (`witness_applies`: the proof's head constant is the named theorem) |
| 15 | kills | clean | `Grade.checkKills` | Grade/Witness.lean | working |
| 16 | hidden checks | clean | `Grade.checkHidden`, `Grade.hiddenDrift` | Grade/Witness.lean | working (each hidden declaration must state what the course wrote: when the item is `meta` (not `module`) or the learner's lines hold syntax, macros, notation, an instance, an attribute, `open`, `variable` or an option (`Prove.readsFragment`), the CLI compiles `HiddenRef` (the protected solution with the fragment appended) into the workspace before learner code runs, pins it, and names it in `GradeRequest.hiddenRefModule`; a hidden theorem's type, or a hidden definition's type and body up to proofs, that differs fails (regression red team: a `macro_rules` turned a hidden statement into `True`); remediation lesson on each failure, also on a `#guard_msgs` pin through `GradeRequest.lessonSpans`; an override the challenge records too, such as `T.ctorIdx`'s `@[implemented_by]`, is course text; with `HiddenRef` compiled, the CLI also walks the appended tactic and syntax nodes of both worker outputs in order (`Prove.rereadFindings`), and the first whose kind the learner's file declares where `HiddenRef`'s is not its own file's fails, so a learner `elab "fail_if_success" …` cannot empty a refusal check (reflect capstone review, selftest row 320)) |
| 17 | mutation | clean | `Grade.checkMutation` (plan: `Prove.planMutation`) | Grade/Mutation.lean, Prove/MutationRun.lean | working (hand mutants and killable systematic mutants; feedback names a systematic survivor only by the definition it touched; only `decide` finding the statement true for a mutant is a survivor, a probe that cannot apply the statement to an input is named as a shape problem) |
| 18 | `either` slots | cli | `Prove.Either` | Prove/Either.lean | working |
| 19 | library variants | cli | `Prove.checkFileLibs`, `Prove.compileLib` | Prove/Check.lean | working (each `libs` entry `M.vK` is `solutions/<item>/libs/M.vK.lean`, compiled as module `M` in its own workspace; the first variant that fails gives the result, its failures named with the variant) |

Which clean checks an item runs is decided by `Prove.cleanChecks` from its `check.toml`.

**Metaprogramming modes (`meta`, §7.8).** A GAP whose solution body starts with a command of
`Gap.metaStarts` (`macro`, `macro_rules`, `syntax`, `notation`, `infix`, `elab`, `elab_rules`,
`declare_syntax_cat`, `initialize`) ships the comment line `-- GAP` (a marker that elaborates); a
region holding only that marker is unanswered, not "answers in, marker left". In `same-file` and
`module` items the graded worker runs with `--skip-io` instead of a gate's `--deny-io`, so learner
syntax, macro and elaborator attributes are accepted (learner elaborators then run while the file is
elaborated: §8.6's limit); check 3 relaxes the metaprogramming commands, and in `module` items
`initialize`, only in regions that hold no locked statement. A tactic whose kind the file declares
(a learner `macro … : tactic`) is the registry entry `macro-defined` (kind `@file-syntax`,
`Grade.fileSyntaxKind`), introduced at 43-03 by the schedule. The statement lock and the axiom and
definition-body checks read constants without the learner's extensions as always, so a
`macro_rules` override of a locked statement's notation fails check 7 (selftest row 259).
`./prove check <ID> --reference` grades the protected solution with role `reference`, as
`check --all` does for every item; an answers or verdicts file is then written from its protected
copy (first answer; verdict plus `./prove <first evidence> <target>`) and graded against it.

**Policy point.** Check 12 decides availability at the item's lesson on every path through it. A
part of a checkpoint, drill or capstone uses its set's step on the paths instead (`Prove.setStep`:
`CP1`, `CP3-S`, `capstone-essentials`, `drills`), so the paths that include the set decide. An
introduction marked reading-only in the schedule (`reading_only: true`, or a list of the row's
items) is carried into `Intro.readingOnly`; the policy skips it (owner rulings 0006 #4 and #7) while
the site still reads it. Shape items that no ordinary entry lists make a form of its own: `(h : e)`
for `cases h : e`, `(e)` for `induction` on an expression, `(=> script)` for `grind => …`,
`(pp)`/`(option)` for the tactic `set_option … in`.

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
* **Facts per anchor** carry the anchor's `line` (`{{fact <key>#<anchor> line}}`). A file's
  `axioms` fact is the union of its declarations' axioms other than `sorryAx`; a `sorry` shows in
  the fact's verdict and `sorry` names (open-12-05-print-axioms-probe §2). `dev facts` deletes an
  output or states file whose source `.lean` file is gone (`--check` reports it), and also scans
  each exercise's protected solution for gate laws.
* **Tactic Predictor and search tactics.** A candidate runs with the environment of its step's
  `ContextInfo`, which already holds the declaration being proved and the file's later
  declarations; a search tactic (`exact?`, `apply?`) can find them. Put an anchor for a search
  tactic in an `example` (open-11-03-predictor-environment).
* **Width.** The worker prints at 100 columns (`Common.ppWidth`), the editor at 120: keep every
  `#guard_msgs` pin under 100 columns (open-04-engine-requests §3).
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
* **Blueprint Viewer (`./prove deps`, `Prove.Cmd.Deps`; lab `blueprint-viewer`).** `./prove deps
  <file> [--json]` elaborates one file (its `IO` skipped) and prints its declaration graph; `--json`
  writes `.prove-out/deps.json`. A model `labs/models/blueprint-viewer/<key>.json` is
  `{ "title": "…", "stages": ["<repository path>", …] }` (the same development at successive points,
  statements first); `./prove dev labs` writes `generated/deps/<key>.json` (§7.13). An identifier
  names its own node when a declaration has exactly its name (`Ns.Bill.even` is never folded into
  the structure `Ns.Bill`), else the longest declaration it extends (a field, a `where` helper); a
  declaration written with `instance` has kind `instance`. The text output prints names relative to
  the file's namespace, and a `blocked` node whose arrows reach no `sorry` says that its `sorry`
  comes through a declaration its source does not name (an instance):

  ```
  { "v": 1, "toolchain": "<lean commit>", "key": "<key>", "title": "…",
    "stages": [ { "v": 1, "file": "<repository path>",
                  "nodes": [ { "name": "Ns.lemma", "kind": "theorem|def|inductive|instance|axiom|opaque",
                               "line": 11, "statement": "<pretty type>",
                               "status": "proved|defined|sorry|blocked",
                               "axioms": ["propext", …], "uses": ["Ns.other", …] } ],
                  "edges": [ { "from": "Ns.lemma", "to": "Ns.other" } ],
                  "sorry": 1, "blocked": 1, "errors": 0 } ] }
  ```

  Nodes come in line order; constructors, fields and recursors fold into their type. `sorry`: Lean
  reported "declaration uses `sorry`" inside the declaration; `blocked`: its axioms hold `sorryAx`
  only through another declaration; `proved` (a theorem) or `defined` otherwise. An edge `a → b`: an
  identifier written in `a`'s statement or proof resolved to `b` (lemmas a search tactic found are not
  edges). `sorry` and `blocked` count nodes, so the viewer shows the count fall across stages. A stage
  with an error is a problem for `dev labs`.
* **Name Forge (`./prove dev names`, `Prove.Dev.Names`).** A model
  `labs/models/name-forge/<lesson>.json` is `{ "names": [exact names], "prefixes": [a namespace such as
  "Nat.Prime", or a name start ending in "_" such as "Nat.add_"], "imports": [optional, default
  "Mathlib"], "package": "math" (default) | "core" }`. `./prove dev names [--check] [<lesson>…]`
  writes `generated/names/<lesson>.json` (§7.13), read from the pinned library by a generated course
  file that the worker elaborates:

  ```
  { "v": 1, "toolchain": "<lean commit>", "mathlib": "<mathlib commit>", "lesson": "30-02",
    "imports": ["Mathlib"],
    "names": [ { "name": "Nat.add_comm", "kind": "theorem|def|inductive|other",
                 "type": "∀ (n m : ℕ), n + m = m + n", "deprecated": "<new name> | yes" (only when set) } ],
    "prefixes": [ { "prefix": "Nat.add_le_", "names": [ same records ] } ] }
  ```

  `names` keeps only the model's exact names; each prefix lists every theorem, definition and
  inductive it covers, in name order (a guess is checked against this list, never against the
  browser's idea of Mathlib). Problems: a name the pin lacks, a prefix that covers nothing, data over
  the 150 KB budget. `./prove dev names <prefix>…` prints what prefixes cover, for the author. Without
  the math package the model is skipped with a note.
* **`./prove ai-check` (`Prove.Cmd.AiCheck`).** `ai-check <file|folder> [--against CONTRACT.lean]
  [--spec S --impl I]`: the file (`.lean`, or a `.lean.txt` fixture) is copied into a scratch
  workspace as `Graded.lean` and elaborated with `--deny-io`; the challenge is the contract, its
  namespaces renamed to the file's when the file declares the contract's names in another namespace
  (`ClockContract` → `Clock`, by the names each declares). The contract's theorems are `locked`, its
  definitions with a `sorry` body are `learner_defs`, its other definitions must be unchanged (check
  8), and the clean process (role `ai-check`) runs checks 5–8 and 13 and lists every theorem's axioms
  (`axiomRows` covers all of the file's theorems for that role). Check 7 then turns a difference of
  reducible notation only (`1440 > m` for `m < 1440`, decided by `isDefEq` at reducible transparency
  in the clean process) into advice. Banned constructs (§7.9 and the hard bans) are reported on every
  line. Without `--against` the challenge is the file's allowed imports, so the file gets kernel
  replay in the clean process and its axioms (open-00-kernel-bypass-free-file request 2), and check 13
  on the file's own theorems (for role `ai-check`, `Grade.checkHypotheses` reads a name the challenge
  lacks from `Graded.lean`). An unused hypothesis is advice that names lesson 12-02, and a run with
  such advice ends "nothing failed, but N hypotheses are never used", never "no problems found". `--spec`
  and `--impl` add `./prove mutate` on a copy. Exit 0 when nothing fails. The output is for the
  terminal; no site data is generated from it.
* **Math registries.** `tools/registry/tactics.math.json` and `constructs.math.json` (sources),
  demos in `tools/registry/math/{Tactics,Constructs}.lean` (`import Mathlib`), give
  `generated/tactics.math.json` and `generated/constructs.math.json` through `dev tactics` and `dev
  constructs` when the math package is set up (kinds read from the worker's nodes, since an
  in-process parse would load Mathlib into `prove`); without it, `--check` says "not checked".
* **Graded TOML files (`Prove.Audit`).** `VERDICTS.toml` (audit items: a verdict and its evidence
  command per pull request) and `ANSWERS.toml` (read-the-state and predict items: one answer per
  question) are graded with the item's other files against the protected copy under `solutions/`;
  a wrong entry names the question and its lesson, never the answer. A protected verdict with
  `shows` reruns an `ai-check` evidence command; a `passed:` summary line never matches (CP4 master
  fixer). With `against` (the agreed contract, from the course root), an `ai-check` evidence
  command whose `--against` names another file, or none, is refused with a message naming the
  contract. A wrong subcommand and a wrong path get separate messages; `p<k>` entries are
  "packages", `pr<k>` entries "pull requests".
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

### Branch fixes (engine owner, 2026-12-02)

The engine items of the branch-fix round, each recorded under "Engine owner resolution (branch
fixes, 2026-12-02)" in its `DECISIONS/open-*.md` file and in `AUDIT-LOG/engine.md`:

* **Registry.** The chapter 20 and 21 tokens, `Nat.gcd_comm`, the 41-00 quotient names, `vcgen`
  (22-05), the location-free `rwa` and the `by` of `show T by tac` are registered with demo regions.
  `./prove dev constructs --check` fails while a token a schedule row places on a path has no entry
  (a row at a lesson on no path is only listed).
* **Check 12.** Binder sub-nodes (`bigOpBinder(s)`, `extBinder(s)`) inside the notation that holds
  them are judged with that notation (`Grade.binderSubKinds`); the argument of `push` is not a library
  use (`Grade.headArgumentTactics`); search tactics (`exact?`, `apply?`, `rw?`, `simp?`, `hint`)
  are refused in a graded file whatever `search` says; a denied config variant (`decide-kernel`)
  refuses only the forms that use its config items; refusals quote at most 40 characters of a
  tactic, never name the paths that skip a lesson, never suggest a denied route, and print a
  required tactic by its name. The worker records a tactic that another package declares
  `@[tactic_alt k]` for a toolchain tactic under `k` (`Worker.standsFor`: Mathlib's `show`). An
  experimental lesson's items follow the chapter's policy (`Prove.withExperimental`).
* **Check 9.** `axioms = "bv_decide"` (also per theorem) admits the certificate axiom of the theorem
  itself (`Common.axiomAllowed`); a `bv_decide` certificate has its own message.
* **Check 11.** A learner definition with an elaboration error is skipped, `sorryAx` arguments are
  not read, and generated auxiliaries are followed as part of their definition (`Grade.isAuxDecl`).
  `planMutation` forbids the implementation by its full dotted name.
* **Check 14.** `witness_applies` looks through projections, `Iff.mp`/`mpr`, `Eq.mp`/`mpr`/`symm`/
  `trans` (`Grade.appliedHead?`).
* **Verdicts.** A one-line answer that kept its marker is "answers in, marker left"; an untagged
  single-position error is a parse error for `expect` as for the "elaborated:" line; a locked
  theorem that stopped Lean is reported with its error, not as missing; `timeout` may reach 600 s
  with a `timeout_reason`.
* **Generated data.** `generated/lean-kinds.json` also reads `tools/registry/math/Kinds.lean` in the
  math package (kept as committed without it); `dev facts` writes `<key>.axioms.txt` for demos and
  `<key>.aicheck.txt` for fixtures with an `<Stem>.aicheck.toml` sidecar; PREDICT files resolve
  `{{name}}`, `{{tactic}}` and `{{fact}}`; a browser version over 6,000 characters uses `#url=`.
* **Commands.** `./prove goals <file>@<anchor>` and `--anchors`; `./prove path <name> --list` sets
  nothing; `dev vacuity` reports "not applicable" for variants that cannot be written (they do not
  elaborate, or the argument type depends on the definition's own parameters, or no kill names an
  object); `dev labs` records runtime exceptions per candidate and `closed-with-sorry`; the
  selftest runs Mathlib rows one at a time (`PROVE_MATH_JOBS`, default 1).

### Mastery pre-flight (engine owner, 2026-12-08)

The engine items of the triage before Phase 4, each recorded under "Engine owner triage (Mastery
pre-flight, 2026-12-08)" in its `DECISIONS/open-*.md` file and in `AUDIT-LOG/engine.md`:

* **Paths.** The `closure` step of `mastery-math` is expanded (`Course.closeRequires`): every lesson
  that a lesson of the variant `requires` and the variant lacks, transitively, goes in course order
  before its first lesson of chapter 40 or later (02-06 on the variant through math-express, for
  44-01). A refusal reads "skipped" in course order (every introduction before the item's lesson)
  and never names the lesson being graded as an introducing lesson (`Grade.notYet`).
* **Metaprogramming (43, 44, `reflect`, `audit-tool`).** Registry entries with demo regions wait for
  their schedule rows: the commands `macro`, `macro_rules`, `syntax`, `declare_syntax_cat`,
  `notation`, `infix` (mixfix), `elab`, `elab_rules`, `initialize`, the tactic and term quotations,
  `(← e)`, ``` ``n ```, `m!`, and the attributes `deprecated`, `reducible`, `irreducible`
  (`tools/registry/core/Constructs.lean` now imports `Lean`). Check 12 judges the parts of a
  command's signature, a quotation's antiquotations and the pieces of `s!`/`m!` with the node that
  holds them (`Grade.metaHolderKinds`, `metaSubKind`), and a `Lean.Parser.*` constant inside such a
  command is part of it. `dev gen` refuses `example`, `#guard`, `#eval`, `#check` and `#print` in a
  `meta` item's hidden fragment, which check 16 cannot lock (`Prove.Dev.Gen.metaHiddenProblems`).
* **Live constants (clean process).** With `GradeRequest.liveConstants`, the clean process reports
  each learner declaration's constants after dead `have`/`let` bindings are dropped, following the
  graded module's auxiliaries (`Grade.liveUses`, `GradeReport.uses`), and those whose type mentions
  a `constructs_deny_types` constant (`UseRow.typeHits`). Check 12 reads them: `names_used` counts a
  constant only when the elaborated proof uses it (dot notation counts, an unused `have` does not; a
  name that is no constant keeps the written-word reading; an inner list gives alternatives), and
  `constructs_deny_types` refuses by statement. `constructs_deny_by_name` also reads the written
  names of the learner helpers a theorem cites, transitively (as `forbid_local`).
* **Starter state.** A file in its starter state is graded against a challenge whose `-- @shipped`
  regions that hold a declaration header keep the starter's header (`Gap.reconstructShippedHeaders`),
  so a review whose flaw is the statement can lock it; `survives <Name>` also accepts failed hidden
  checks that report "your statement `<Name>`" (`Common.Outcome`).
* **Trust ladder (41-05).** `./prove check … --sandbox` is built (`Prove.Sandbox`): after Layer A,
  every Lean file that met `goal = "pass"` goes through `lake comparator` in a self-contained project
  under `.prove-out/ws/` (challenge rebuilt from the solution, `theorem_names` the locked and kill
  theorems by full name, `definition_names` the `learner_defs`, a hand-written dependency-free
  `lake-manifest.json`); sets (`--capstone`, `--checkpoint`) and `--all` (CI) included.
  `learner_statements`, `libs` and `meta = "module"` items are said to be graded by Layer A only;
  math-package items and hosts without `bwrap` are a setup problem (exit 2). `./prove doctor` says
  why the sandbox is unavailable (`Prove.sandboxProblem?`); `my-proofs export` writes the core
  project's manifest, so `lake check` runs on it with no `lake build` outside its sandbox.
* **Smaller items.** `./prove url <capstone>[-<part>]`; `drills/CARDS.md` headings use the card's
  own `id`; selftest rows 286 to 294 (row 287 `needs = "sandbox"`, rows 289 and 290 a planted
  math-lens Mastery item `46-02-ex1` with library variants built on Mathlib and a hidden
  `#lint only docBlame`).

### Mastery fixes (engine owner, 2026-12-09)

The engine items of the Mastery fix round, each recorded under "Engine owner resolution (Mastery
fixes, 2026-12-09)" in its `DECISIONS/open-*.md` file and in `AUDIT-LOG/engine.md`:

* **Math-lens items of chapters 40 to 45.** `Common.resolveItem` looks for an item in both
  packages' folders of its chapter and takes the one with a solution mirror; lesson and chapter
  targets (`./prove check 45-05`, `./prove check 45`) read both folders (`Common.chapterDirs`).
  A math-package item of a Mastery lesson is judged on `mastery-math` only (`policyInput`).
* **One toolkit on every Mastery path.** A core item also counts the math registry's introduction
  of a form the core registry has (same tactic kind and predicate; same construct kind or
  constant): `split` (33-01), `simpa` (30-05), `ext` (32-01), the cast tactics (31-02) and `^`
  (30-01) count on `mastery-math` through math-express. With the schedule's `subst` row at 40-03
  on `mastery-math`, every Mastery path has the spine's toolkit by chapter 40.
* **Check 9 and `./prove axioms` agree with `#print axioms`.** `Common.axiomsOf` reads each
  constant from the kernel's environment first: after the kernel refuses a theorem, Lean's error
  recovery adds it there as an axiom while the elaborator keeps the refused value
  (`Common.recoveredAxiom`). The worker gives such a constant the range of the kernel error that
  names it, so a refused hidden check stays in the appended part, and `./prove axioms` names it
  ("the kernel refused this declaration on line N").
* **Check 12.** `constructs_deny` entries ending in `.*` deny a namespace, except the names in
  `constructs_allow`; a quotation in the pattern of a `macro_rules` or `elab_rules` alternative is
  part of the command; a conv-mode word (`lhs`, `rhs`, `arg`, `enter`, conv `rw`) is judged as a
  form of the `conv` that holds it; `tactics_require` with a form id that has a shape item
  (`cases-eq`) needs that item, and is met by every kind with it (`cases h : e`, `rcases h : e`);
  `warnings = "deny-deprecated"` refuses deprecation warnings in learner lines; `names_used` reads
  the proof after beta reduction and counts `X._simp_N` as `X`.
* **Check 11.** The equality transport of a compiled `match` (`Eq.ndrec`, `HEq`, …) is logic, and
  with `"match"` in the vocabulary the definition's own matchers are not read. The walk reads the
  compiled definition (`brecOn`, `below`), so an entry that names a type allows its eliminators.
  An object a kill names is allowed when the vocabulary names it exactly (a setoid a lifted
  definition must name).
* **Check 16.** An item whose goal is an `error` outcome also needs its hidden checks to pass
  (`Outcome.satisfiedBy`), and they are reported, not deferred, while its expected error stands; a
  hidden check the kernel refused, an unknown free variable, two statements that print alike and a
  failed hidden `#lint` (the whole report, one block per line) each get their own wording. In
  starter state the hidden theorems' axioms stay out of `expect`.
* **Message kinds.** `dependent-elimination`, `induction-index-not-variable`, `recursor-no-code`,
  `prop-large-elim`, `not-defeq` (`tools/registry/core/Kinds.lean`), `kernel-type-mismatch` and
  `monad-eval` (`KindsMeta.lean`, which imports `Lean`: that import changes other probes' text),
  `lint-failed` (math probe).
* **Generated data.** `check --all` and `dev facts` also run the `.lean` fixtures with a sidecar
  inside an item folder (an AI item's `output/`, a gate's `audit/` and `asked/`) as plain files
  with their `IO` skipped; `<Stem>.aicheck.toml` may leave out `against`. A sidecar's `imports`
  silences the free-file import advice for those modules.
* **Smaller items.** Audit verdicts may grade a taxonomy `tag` and name their entries with `noun`;
  `shows` also reruns `axioms` evidence. A region marked `-- @header-extras` keeps the learner's doc
  comment and attribute lines out of the starter and the challenge. `libs` items print a passing
  variant's deprecation warnings and word the variants line by how many variants failed.
  Systematic mutants leave out match arms whose right side starts on the next line. `./prove path`
  filters `--list` by the lens, prints a capstone choice as one step, and writes nothing for
  `--help`, an unknown flag or a bare `./prove path`. `scripts/ci/gate-attacks.mjs` checks each
  part's reference before its attacks and runs `ai/<item>/cheats/`; `taxonomy.mjs` fills gate
  READMEs.
* **Lean facts relied on (4.36.0).** `Environment.find?` answers from the elaborator's view and
  `Environment.constants` (and `toKernelEnv`) from the kernel's; `addDecl` adds a refused
  definition or theorem to the kernel as an axiom of the same type (`AddDecl.lean`, `addAsAxiom`);
  a `def`'s reducibility hint records a height computed from the constants of its value, and an
  `abbrev` has none, so a supplied `def` whose value names a learner definition differs between the
  challenge and the learner's file in its hint (comparator compares it; Layer A does not).

### Phase 5 fixes (engine owner, 2026-12-09)

* **One import state in the grading process.** `Grade.loadCtx` reads the graded module's imports
  once (`Grade.importBase`, `importModulesCore`) and finalizes the challenge, the graded module,
  `HiddenRef` and check 6's import environment on top of it (`Grade.finalizeOn`). A second
  `importModules` of `import Mathlib` in one process cannot map the `.olean` files again at their
  base address and copies them into memory: four environments peaked at 22.4 GB (30-01-ex1,
  starter); one import state peaks at 7.0 GB, most of it the mapped files the worker maps too.
  `GradeReport.peakKb` and `WorkerOutput.peakKb` (`Common.peakRssKb`, `VmHWM`) go to the raw log's
  `peak memory:` line; selftest row 352 (`max_grade_mb = 8000`) fails above 8,000 MB.
  `./prove doctor` grades 30-01-ex1's reference through the worker and the grader when Mathlib's
  build is downloaded, prints both peaks, and warns when `MemTotal` is below the larger plus 4 GB
  for the editor (`Prove.doctorMathItem`; the item's raw log is kept). `.devcontainer/math`
  stays at 16 GB, with the new figures in its comment.
* **Hidden checks.** `-- @msg <text>` (`Prove.fragmentMsgSpans`, `GradeRequest.msgSpans`) replaces a
  failing check's source in the report; `-- @lesson a|b` resolves to the first lesson on the
  learner's path (`Prove.pickLesson`). In the graded worker an appended `#guard a == b` that fails
  adds `left side … evaluated to …` and `right side …` lines (`Worker.guardSides`, evaluation with
  `#eval` in the appended part only); check 16 prints "`a` evaluated to 16; expected 10"
  (`Grade.guardSides?`). Drift of a hidden statement prints both sides with `pp.parens` and no
  notation when they print alike, with notation advice when the learner's file declares a parser
  (`Grade.declaresNotation`). A name the fragment tags or `HiddenRef` declares is never reported as
  the learner's `Hidden` name (reflect capstone §3).
* **Reports.** A single `.lean` file with GAP regions outside its item folder is "not graded"
  (`Prove.markCopy`, exit 1); copied folders name the way forward (`Prove.copyWayForward`); an item
  of several files ends with `<ID>: done` or `<ID>: not done (…)` (`Prove.itemSummary`); every
  verdict prints its raw log line (the log already leaves out supplied `#eval` values); while a file
  has errors, the checks that wait for an erroneous declaration are one `builds:` line and no
  `revisit` is printed (`Prove.refineFindings`); a GAP holding a refused line is not "done"
  (`Prove.progressLine`); a non-item file advises on each unused theorem hypothesis
  (`Prove.unusedHypAdvice`); `Classical.choice` that reaches a theorem through a file declaration
  names it and the step in it (`Grade.classicalVia`); an unknown name or tactic that a math file's
  narrow imports leave out names its lesson, the module and the imports (`Prove.importAdvice`);
  a linter warning prints through its first continuation line, and a hypothesis kept unused on
  purpose has its note under its warning.
* **Check 12 wording.** Names are echoed as written; a deprecated alias says what to write
  (`Grade.deprecatedFor?`, read from Lean's warning); `Grade.nameRoute` and `Grade.constructRoute`
  give a route for the names and kinds the Phase 5 walks met; a `match` inside `by` names
  `cases … with` (08-03); "course registry" is gone; in `macro_rules` and `elab` bodies the advice is
  "write it with what the course has introduced". Not done: listing introduced names with the same
  head symbol (needs heads from the worker and the registry, about 70 lines; deferred with the
  ceiling, `DECISIONS/open-engine-ceiling-phase5.md`).
* **Commands.** `next` counts checkpoint, capstone and drill steps by their own IDs, puts each
  chapter's gate after its last lesson, counts earlier steps without a pass and lists them with
  `--gaps`; bare `path` prints the usage, the paths and lenses and an example; `url` refuses an ID
  the course does not have (exit 2, closest lesson); `goals` prints "1 goal", each step's goals
  after it, and the case a `| … =>` line opens; `my-proofs export` writes `.gitignore` (`/.lake/`);
  with `--root`, a relative file argument resolves against the given course when the current
  folder is outside it (`Prove.rootFlagRef`); learner help has no AUTHORING section numbers.
* **Shims and installers.** `prove`, `prove.cmd`, `prove.ps1` fall back to `$ELAN_HOME/bin` (or
  `~/.elan/bin`) when `lake` is not on `PATH`; `get-tools.sh` prints the profile line for the
  detected shell; `get-tools.ps1` forces TLS 1.2, unpacks with `tar.exe`, adds elan's folder to the
  user `PATH` and ends "close and reopen the terminal".
* **CI.** `scripts/ci/checkpoint-lines.mjs` (integrity workflow, `check-all.sh`): a checkpoint
  states answer that is a line number needs a `# attempt/<File>.lean, line N: `…`` pin whose text
  is on that line of the shipped attempt. The selftest's `touch_worker` loop uses `touch -c` and is
  killed and awaited before the verdict checks.

## 8. Known gaps and decisions still open

* **Engine budget.** Owner ruling 0006 #24 sets 15,000 lines for the full engine, measured as
  `find tools -name '*.lean' -not -path 'tools/selftest/*' -not -path 'tools/registry/*' | xargs wc -l`;
  each round records the count in `AUDIT-LOG/engine.md`, and each remaining feature has a line
  estimate in its `DECISIONS/` entry. The estimates recorded on 2026-12-01 are listed in the
  AUDIT-LOG entry of that day; if they add up to more than 15,000, the engine owner proposes a
  consolidation before Phase 3.
* **Compile-time I/O outside gates.** §7.9 makes `#eval` with `IO`, `@[implemented_by]` and
  `unsafe` warnings in ordinary exercises; since red-team round 3 the worker does not run such
  code there either (section 2). Items that import `Lean` (`meta` items) can define elaborators,
  whose code runs with `IO` while the file is elaborated; that stays the documented limit of
  §8.6, with the clean grader's import and workspace checks behind it. A process
  that learner code starts with `setsid` escapes the group kill and could still rewrite workspace
  files while the clean process runs; §8.6 and §8.7 document this as Layer A's limit, which
  `--sandbox` (comparator, core items) is for. On Windows the pipes and the missing process groups keep the
  round-1 behaviour (a grandchild holding the pipe can delay the end of a check).
* **Unscheduled syntax.** `abbrev` (allowed in helpers by §7.6), leading-dot names (`.inr`) and
  `<|` have no row in §4.3, so check 12 refuses them ("not part of the course yet", with the source
  quoted; a leading-dot name is told the constant it resolved to); a schedule decision is needed.
  Term `have` and `suffices` count as introduced with the tactics of the same keyword (04-04,
  `Grade.termFormTactic`); `(· …)`, `open`, `protected`, `section`, `variable` and term `let` are
  registered at their §4.3 lessons, and `@[simp]`/`@[grind]` by attribute name (10-01, 10-03;
  always allowed inside a `helpers` region, §7.6). The Essentials path skips 01-06 and 02-06, so
  at 05-06 `protected`, `section`, `variable` and term `let` are still refused there, and the
  message says they are introduced in a lesson not every path takes. The classical-axiom message names `by_cases` and friends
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
* **Comparator** (`--sandbox`) runs core items only. Math-package items need a sandbox project with
  Mathlib as a dependency (its manifest and oleans readable inside `bwrap`): not built yet, so the
  `math-comparator` CI job reports them as setup problems; it is non-blocking (owner ruling 6).
* **`check --all` sharding.** `./prove check --all [--core | --math] [--shard K/N]` keeps one
  package (`Job.isMath`) and the jobs whose position in that package's list is K modulo N, so the N
  shards together are the whole run and an item's shipped and reference checks share a shard
  (`AllScope`). `.github/workflows/proofs.yml` runs the core package in two shards and the math
  package in its own shards (the Mathlib cache keyed by the math manifest, one Mathlib elaboration
  at a time); `gate-attacks.mjs` and `referenced-items.mjs` take the same `--shard K/N` (by part ID
  and by item). `parMap` is a pool: each of its threads takes the next job when it is free.
* **Branch and Mastery items and check 12** (open-engine-branches §1 to §3). The modes work; the
  metaprogramming commands of 43 and 44 and the Lean API constants their lessons teach have rows
  since 2026-12-09 (43-01 to 44-05; `initialize` at the step `capstone-audit-tool`). Syntax a graded
  file declares (a learner or supplied `notation`, `infix`, `syntax … : term`, a declared category's
  forms, `elab … : term`) is available wherever a syntax-declaring command is
  (`Grade.fileSyntaxCommands`, 43-02 on), as a file's own tactic is `macro-defined`. `^` (30-01 on the math paths) and the Mathlib names chapters 30 to 36 teach have rows
  since the branch fixes of 2026-12-02; a construct row's `also_introduced_in` entries reach the
  generated registry (`Prove.rowsWithAlso`). The selftest rows of the `meta` modes tolerate check 12 for that
  reason only. The Name Forge and Blueprint Viewer site labs are requested of the site owner (§4).
* **`ai-check` limits.** A folder is checked file by file; Blueprint edges are written identifiers
  only; the fixtures of a `meta = "module"` item report on its last file, and its raw log omits them.
* **Proof Theater, own file.** `goals --json` carries no source text, so a learner's file shows
  tactics without the source pane.
* Hostnames are not normalised (§8.10 lists them); no engine output contains one today.

## 9. Change requests to `Common`

Add a dated entry: who, which module, what change, why. The architect merges or answers here.

* 2026-12-09, capstone fixer (reflect, audit-tool), merged; every caller updated, `lake build` and
  `./prove dev selftest` green:
  * `Common.CheckToml`: key `initialize_in` (`meta = "module"` only); `Grade.lintFile`,
    `Grade.lintNodes` and `Grade.Lint.judgeLine` take `initOk`, which `Prove.checkFile` sets for the
    files it names. Why: AUTHORING §7.9 allows `initialize` "in `Audit/Attr.lean` only", and check 3
    relaxed it in every region of a module item (open-capstone-audit-tool-requests §6; selftest row 348).

* 2026-12-09, engine owner (Mastery fixes), merged; every caller updated, `lake build` and
  `./prove dev selftest` green:
  * `Common.Paths`: `resolveItem` searches both packages' folders of a chapter; `chapterDirs`. Why:
    math-lens items of chapters 40 to 45 (open-45-05-math-item-lookup).
  * `Common.AxiomWalk`: `axiomsOf` reads the kernel's environment first; `recoveredAxiom`. Why:
    `./prove axioms` disagreed with `#print axioms` after a kernel error (open-44-05-hidden-kernel-wording).
  * `Common.Outcome`: an `error` outcome also needs no failed hidden check. Why: open-drills §6.
  * `Common.CheckToml`: keys `constructs_allow`, `warnings`. Why: open-44-deny-namespaces §1,
    open-45-engine-requests §3.
  * `Common.Gap`: `GapRegion.headerExtras` (`-- @header-extras`), `dropHeaderExtras`. Why: open-46-requests §1.

* 2026-12-08, engine owner (Mastery pre-flight), merged; every caller updated, `lake build` and
  `./prove dev selftest` green:
  * `Common.GradeSchema`: `GradeRequest.liveConstants`, `denyTypes`; `UseRow` and
    `GradeReport.uses` (each with a default). Why: `names_used` and the statement-based deny read
    the elaborated proof, which only the clean process sees (open-23-names-used-dot-notation,
    open-35-type-based-deny).
  * `Common.CheckToml`: key `constructs_deny_types`; `names_used` entries may be lists of
    alternatives (kept as `"a | b"`). Why: open-35-type-based-deny, open-35-names-used-applied.
  * `Common.Gap`: `reconstructShippedHeaders`. Why: a review whose flaw is its statement could not
    lock it without printing the fix on the first run (open-20-review-statement-lock).
  * `Common.Outcome`: `survives <Name>` also accepts failed hidden checks on statement `<Name>`.
    Why: open-24-engine-messages §7.

* 2026-12-01, engine owner (branch preparation, round 3), merged; every caller updated, `lake build`
  and `./prove dev selftest` green:
  * `Common.Gap`: a gap whose body starts with a metaprogramming command (`metaStarts`) ships the
    placeholder `-- GAP`. Why: `meta` items (43, 44, `reflect`, `audit-tool`) have gaps of commands,
    and `sorry -- GAP` is not a command.
  * `Common.Paths`: `ItemFiles.solutionFor` keeps a file's folder inside the item (`Audit/Attr.lean`).
    Why: `meta = "module"` items have module folders.
  * `Common.GradeSchema`: `GradeRequest.libModules`. Why: library variants (check 19) and the
    modules of `meta = "module"` are compiled into the workspace, and the clean grader must accept
    exactly those imports from there.

* 2026-12-01, engine owner (spine round 2), merged; every caller updated, `lake build` and
  `./prove dev selftest` green:
  * `Common.Id`: `ItemKind.part`, `Target.set`, `setScope?`, `ItemId.isPart`; `isGate` holds for
    parts. Why: checkpoints, drills and capstones (open-CP1-engine-requests §1).
  * `Common.Paths`: `setDir?`, `partDir`, `resolveItem` for parts. Why: the same.
  * `Common.Outcome`: `survives <Name>`; `error unclassified` matches an empty kind. Why:
    open-12-gate-requests §3, open-10-engine-requests §2.
  * `Common.CheckToml`: keys `constructs_deny_reason`, `tactics_deny_by_name`, `vocabulary_deny`,
    `version_scoped`, `helpers_checked`, `simp_args`; `vocabularySet` (an explicit `[]`); by-name
    table keys read unescaped; the by-name names may be any declaration (`dev gen` checks them); a
    `learner_defs` item graded by hidden checks or mutation needs no `kills`. Why: the requests of
    those names; AUTHORING §7.8 should list the new keys (owner).
  * `Common.GradeSchema`: `GradeRequest.vocabularyDeny`. Why: open-12-04-vocabulary §1.
  * `Common.Registry`: `Intro.readingOnly` (written only when set). Why: owner rulings 0006 #4, #7.
  * `Common.FrontMatter`: quote-aware flow lists. Why: open-02-01-front-matter-constructs.
  * `Common.Normalize`: `?m.<k>` numbered by first appearance. Why: open-04-engine-messages §4.
  * `Common.Gap`: a definition by equations in a statement GAP; the overlay names a ` by` added to
    a statement line. Why: open-CP2-requests §4.1, open-03-engine-requests §4.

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
