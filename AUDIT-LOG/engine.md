<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Audit log: the engine

One entry per reviewed engine feature (`tools/`, the shims, `scripts/get-tools.*`), newest last (AUTHORING §12.13). Reviewers are named by role, never by name. Chapters have their own files (`AUDIT-LOG/<NN>.md`); capstones share `AUDIT-LOG/capstones.md`.

## Entry format

```
### <feature> · <date> · <commit>

- Reviewer role: builder agent | engine owner | programmer reader | mathematician reader | student-level reader
- Scope: the files and commands reviewed
- [ ] Behaviour matches AUTHORING (cite the section)
- [ ] Selftest rows exist for every attack and honest variant this feature touches (§8.7)
- [ ] Every Lean behaviour relied on is a generated fact or a committed demo (§9.5, §12.12)
- [ ] Output is normalised: no absolute paths, no personal data (§8.10, §13.1)
- [ ] Line count against the budget (§16.1 step 5: Phase 0 slice under 6,000 lines of Lean in tools/)
- Notes:
```

## Entries

### Phase 0 scaffold: shims and get-tools · 2026-11-29 · not yet committed

- Reviewer role: builder agent (integrator)
- Scope: `prove`, `prove.ps1`, `prove.cmd`, `scripts/get-tools.sh`, `scripts/get-tools.ps1`, `tools.lock`
- [x] Shims are three lines or fewer and run `lake --dir <repo> exe prove "$@"` (§8.1). On a scratch package with the same shape, the POSIX form kept the caller's working directory, passed arguments with spaces intact, returned the executable's exit code, and Lake's build messages went to standard error, not standard output.
- [x] `get-tools.sh` installs elan from its release archive and the toolchain from its release archive, each checked against `tools.lock`; ran end to end on a Linux x64 host (`.tar.zst` path) and inside the pinned dev container image as its user (`.zip` path); a second run on an installed toolchain made no download.
- [ ] `get-tools.ps1` not yet run on Windows.
- [ ] Engine features: none reviewed yet (the engine slice is in progress).

### Phase 0 engine slice, integrated end to end · 2026-11-29 · not yet committed

- Reviewer role: builder agent (integration lead)
- Scope: `tools/Prove/**` wiring (`Check`, `Cmd/Goals`, `Dev/Facts`, `Dev/Selftest`, `Cli`), `tools/Grade/Axioms.lean` and `Witness.lean` messages, `tools/Common/Paths.lean` (`statesFile`, `outFile`), the planted gate `05-gate` and examples in `tools/selftest/course/`, rows `variants/11`–`16`, the attack corpus run through the CLI, `site/build.mjs` facts reader, `site/test-fixtures/regen.mjs`, `scripts/ci/check-all.sh`, `.github/workflows/{integrity,proofs,site}.yml`
- [x] Behaviour matches AUTHORING §8.3 and §8.5: `./prove check 05-gate` on the untouched starter prints "starter state" (exit 0); `./prove check 05-gate --reference` prints "goal met: pass, checked by the kernel against the locked statement" with the statement, definitions, hypotheses, witness, hidden-check and 05-06 policy details (exit 0).
- [x] Selftest rows: `./prove dev selftest` gives 55 rows, 0 failing, through the real CLI: 16 on `tools/selftest/course/` and all 39 attack cases, each failing on its named check; plus the authoring lints on both planted courses (a planted starter drift was caught) and every extractor golden case.
- [x] Lean behaviours relied on were run on 4.36.0: `Classical.byContradiction` brings `Classical.choice` into the axiom closure (row 13); a learner declaration under `Hidden` makes the fragment's declaration fail with "has already been declared" (row 14); Lake replays a cached module's warnings on a later `lake build` (checked with a planted unused variable, then reverted), so the CI warning grep sees them.
- [x] Output is normalised: workspace paths stay out of the verdict lines; `generated/out/` files use course-relative paths.
- [ ] Line count: about 7,400 lines of engine Lean in `tools/` (about 5,200 code lines) against the 6,000-line Phase 0 limit; see tools/ARCHITECTURE.md section 8.
- Notes: the site fixture's facts, states, outputs and Tactic Predictor outcomes are now written by the engine (`./prove --root site/test-fixtures/course dev facts`, `./prove goals --json`), and the Proof Theater was checked in a browser on the fixture page and with an uploaded `proof-states.json` of the planted gate's solution. The comparator CI job is non-blocking (owner ruling 6) and `--sandbox` is still a stub.

### Red-team round 1 fixes (grader) · 2026-11-29 · not yet committed

- Reviewer role: builder agent (grader fixer)
- Scope: the 35 round-1 findings in `tools/selftest/redteam/{r1-statement,r1-kernel,r1-engine,r1-honest}`; every repro was re-run before and after the fix. Files: `tools/Common/{Text,Gap,Paths,WorkerSchema}.lean`, `tools/Worker/{EvalGuard,Run}.lean`, `tools/Grade/{Lint,Ctx,Witness,Axioms,Statement,Policy,DefBody}.lean`, `tools/Prove/{Check,Refine,Verdict,Ctx}.lean`, `tools/Prove/Dev/{Selftest,Facts}.lean`, `tools/registry/{constructs.core.json,structural.json,core/*.lean}` and the regenerated `generated/{constructs.core,structural-kinds}.json`.
- [x] Behaviour matches AUTHORING §7.6, §7.9, §7.10, §8.3, §8.5 (cited per fix below).
- [x] Selftest rows: variants 17–53 and attack cases 48–51, one per finding (attacks fail, honest variants pass); `./prove dev selftest`: 96 rows, 0 failing. Existing row 13's message regex follows the new classical-axiom wording.
- [x] Lean behaviours relied on were run on 4.36.0 and are listed in tools/ARCHITECTURE.md section 7 (builtin elaborator added at run time takes effect; the `IO` world token is opaque; `run_*` kinds; attribute entries visible with `loadExts := false`).
- [x] Output is normalised: new messages use course-relative paths (the UTF-8 message no longer prints an absolute path); crash logs are capped at 20,000 characters per stream.
- [ ] Line count: about 8,100 lines of engine Lean in `tools/` (was about 7,400), still over the 6,000-line Phase 0 limit (tools/ARCHITECTURE.md section 8).
- Notes, one line per finding (fixed unless said otherwise):
  - Hidden-namespace shadow (r1-statement 01, 04; r1-engine a01c): the clean process fails every learner-part constant with a `Hidden` name component (`GradeCtx.learnerHiddenNames`, §7.10); the text and parser lints cover `namespace Hidden` and `«Hidden»`. Attack rows 48, 49; variant 21.
  - `«/-»`, `«"»`, `«x/-»` and `s!"{'"'}"` hiding bans (r1-statement 02, 05; r1-kernel k01, k11; r1-engine a01): the blanker lexes `«…»` and interpolations as code, and check 3 runs again on the worker's syntax nodes and tactics (`Grade.lintNodes`), so text tricks cannot hide `set_option`, `initialize`, `private`, `#exit`, attributes or §7.9 commands. Variants 17–19.
  - Helper named like the witness (r1-statement 03; r1-engine a08; r1-honest 23): appended witnesses resolve in the appended part only (`GradeCtx.resolveWitness`), also for checks 8 and 9. Variant 26.
  - Challenge `.olean` forged by `#eval` (k03, k04): the challenge worker now runs first and its files are pinned in memory; a change is undone and fails check 7 (§8.3 step 2). In gates `--deny-io` stops the `#eval` before it runs. A background process outliving the worker stays Layer A's documented limit (§8.6, §8.7). Variants 24, 25.
  - Namespace escape (k10): `namespace`, `section` and `end <name>` are refused in GAP regions (text and parser), and hidden checks count only under their exact `<File>.Hidden.<name>`; the message names the namespace they ran in. Attack row 50.
  - `#eval` with `IO` split over lines (k02, a02): `Worker.EvalGuard` (worker flag `--deny-io`, set for gates) refuses an `#eval` whose type unfolds to `IO.RealWorld`, and `run_cmd`/`run_elab`/`run_meta`, before they run (§7.9); no file is written. Variants 22, 23.
  - `@[implemented_by]` behind a hidden `#guard` (k13): the clean process reads `implemented_by`, `extern` and `csimp` entries from `Graded.olean` and fails check 16; the gate lint also refuses the attribute again on parser nodes. Attack row 51.
  - Open comment after `«"»` (k12): check 3 names the GAP; hidden-check and witness lines become one line without a lesson. Variant 20.
  - Final newline, BOM, trailing spaces (a03*, r1-honest 20, 21, 40, 41): blank lines at the end of the file are ignored like line endings; trailing spaces and indentation are named; a BOM is named once and stripped for the rest of grading. A BOM still fails on purpose: Lean, and so the learner's editor, rejects it. Variants 29–32.
  - Extra, renamed, missing and lock files (a04, a09, a17, a17b): only the solution mirror's files are graded; dot-files are skipped; extra files get advice, a missing or renamed file a learner-side failure (exit 1). Variants 33–36.
  - Backup chapter folder (a10): the folder with a solution mirror wins; several unmirrored ones are named. Variant 37.
  - `./`, `../` and `.` targets (r1-honest 70): paths are resolved with `realPath` (root too), and a file or folder holding `check.toml` is always graded as its item, never as a plain file. Variants 27, 28.
  - Marker left on a working answer, partial progress (a14, a15; r1-honest 50, 67): §7.6's "g1 still has its GAP marker" message; a `progress:` line replaces "starter state not as expected", without the unfinished gaps' `sorry` or hidden-check lines. Variants 38, 39.
  - Crash, timeout, encoding (a05, a06, a07, a18, a18b): "not elaborated: …" replaces "elaborated: no errors"; a stack overflow is named with the file's `#eval` lines; the timeout names the item's limit (the last command reached is still unknown, since the worker is killed: open); a non-UTF-8 file gets a learner-side message with a relative path. Variants 40–43.
  - Error text and cascades (r1-honest 52, 53, 56, 58, 62–64, 66): the first error is printed in full (the raw log has every message); a `sorry` Lean inserted after an error is not reported; hidden checks that only inherit the learner's errors, gaps, changed statements or axioms become one line without a lesson; theorem-only gates no longer say "your definitions". Variants 44, 45.
  - `show … from`, `match`, `∘`, `|>` (r1-honest 17, 02, 33, 11): `fromTerm` and `matchDiscr` are structural sub-kinds; `match … with`, `∘` and `|>` are registered at 02-03 (§4.3). Variants 49–51, 53.
  - Implicit binders on a gate theorem (r1-honest 22): the lock still ignores binder info; an advice line says the hidden checks pass the arguments explicitly, and the hidden-check lines are folded. It still fails (the finding's second option). Variant 48.
  - Policy wording (r1-honest 02, 12, 42): the source is quoted, one line per use (outermost node), the introducing lesson is named, `.inr` gets "write `Or.inr`". Variant 52.
  - `abbrev` helper (r1-honest 07): not fixed. §7.6 allows it in helpers but §4.3 schedules no lesson for it; the owner decides whether to schedule it or drop it from §7.6. Leading-dot names and `<|` are likewise unscheduled, and `@[simp]` (10-01) is correctly refused at 05-06.
  - `by_cases` under `constructive` (r1-honest 54): the message names `by_cases`, `Classical.em`, `Classical.byContradiction` and `by_contra`; it links no lesson (the clean process has no registry: open). Variant 47.
  - `lemma` keyword (r1-honest 57): a targeted hint, and the hidden-check cascade is folded. Variant 46.

### Red-team round 2 fixes (grader) · 2026-11-29 · not yet committed

- Reviewer role: builder agent (grader fixer, round 2)
- Scope: the 28 round-2 findings in `tools/selftest/redteam/{r2-statement,r2-kernel,r2-engine,r2-honest}`; every repro was re-run before and after the fix (outputs compared). Files: `tools/Common/{WorkerSchema,Gap,Paths}.lean`, `tools/Worker/{EvalGuard,Run,Messages}.lean`, `tools/Grade/{Axioms,Witness,Statement,Policy,Lint,Cli}.lean`, `tools/Prove/{Main,Spawn,Check,Verdict,Refine,Course}.lean`, `tools/Prove/Cmd/Goals.lean`, `tools/Prove/Dev/{Selftest,Facts,Gen}.lean`, `tools/registry/{constructs.core.json,structural.json,core/Constructs.lean,core/Structural.lean}`, the regenerated `generated/{constructs.core,structural-kinds}.json`; new repros `r2-engine/a01b-implemented-by-swaps-grader` and `a05b-implemented-by-grandchild`.
- [x] Behaviour matches AUTHORING §7.5, §7.6, §7.8, §7.9, §8.3 step 6, §8.5, §8.6 (cited per fix below).
- [x] Selftest rows: variants 54–90 and attack cases 52–53 (attacks fail, honest variants pass); rows 07, 24, 52 and attack cases 30–32 follow the new wording or reach their check by another route. The runner gained `absent`, `log`, `max_seconds`, `empty`, `symlink` and `iso` (an isolated engine copy, so rows that rewrite the engine never touch the shared `.lake/build/bin`). `./prove dev selftest`: 135 rows, 0 failing; lints clean; golden cases match.
- [x] Lean behaviours relied on were run on 4.36.0 and are listed in tools/ARCHITECTURE.md section 7.
- [x] Output is normalised: new messages use course-relative paths; learner messages are capped (20,000 characters each, 1,000,000 in all) in the worker JSON and the raw log.
- [ ] Line count: about 8,800 lines of engine Lean in `tools/` (about 7,600 without blank and comment lines), still over the 6,000-line Phase 0 limit.
- Notes, one line per finding (fixed unless said otherwise):
  - Forged worker output (r2-kernel x13, critical): `sorry` comes from the clean report's axiom rows of the locked and kill theorems too, so the worker JSON can only add failures; a graded worker with a non-zero exit code counts as stopped. Variant 59 (the forge through `@[implemented_by]` + `#guard`; the forged JSON was confirmed in the workspace).
  - Grader binary swapped (r2-engine a01, critical): the clean grader is the running `prove` binary (`prove --grade`, through `/proc/<pid>/exe` on Linux; elsewhere `prove-worker` with a content digest compared before and after); the request is written after the worker, the report comes back on standard output; registries and lessons are read before learner code runs; an exercise `#eval` with `IO` (and `run_cmd`/`run_elab`/`run_meta`) is not run (`--skip-io`, a warning, §7.9); a replaced `prove-worker` is named and deleted. Variants 60 (`@[implemented_by]` route, the binary really replaced in the `iso` copy), 61 (`#eval` route).
  - Grandchild holds the pipe (a05): workers run in their own process group with output in temporary files; the group is killed when the worker ends or at the deadline. Variant 67 (`max_seconds = 60`; a direct worker run confirmed `sleep 150` is started).
  - `«<missing>»` summary and typos (r2-statement 12–15, r2-honest 54): no axiom row for a theorem the file lacks; the dead `.<missing>` branch now matches `Name.str _ "<missing>"`; the summary reads "`not_or_split` is missing from your file"; the statement lock names the close declaration, a `_root_` name or a doubled namespace. Variants 54–57.
  - `protected` locked theorem (r2-statement 09): the statement lock fails with "must not be `protected`"; the hidden-check lines and the policy line on that line are folded. Variant 58.
  - `@[irreducible]` / `noncomputable` learner definition (r2-statement 17, 18): the hidden-check advice names the cause; an appended witness with an error reads "did not elaborate", not "contains `sorry`". Attack cases 52, 53.
  - `./prove axioms` allow-list (g03): the item's `check.toml` (or a sidecar) sets the allow-list. Variant 62.
  - `sorry` in an `example` (g07): fails with the line ("this `example` still contains `sorry`"). r2-honest 68 wanted a pass; §7.8 ("no sorry") and g07 decide it. Variant 63.
  - Added import lines (g11, g12, x12, r2-honest 50): the overlay says "line 1 adds `import …`; the file's header is fixed"; the import check's allow-list line is folded; a header that did not parse skips the clean process (no kernel-replay line); the summary prints the outcome's first line only. Check 5 keeps a planted case through a reference solution (variant 90). Variants 64, 65, 85; attack case 32.
  - Passing witness wording (x13b, g08): "the witness `hyps_sat` is proved (axioms within the allow-list)". Variant 66 (raw log).
  - Concurrent `progress.json` (a09): atomic writes (temporary file and rename); a damaged file is read as empty with a note; a progress problem never changes the exit code. race.sh: 0 of 320 runs broken. Variant 68.
  - Exercise backup folder (a04): the mirrored folder wins; the copy gets advice. Variant 69.
  - Copied folder or symlink in a chapter (a07, a08): links are not followed; a stray item folder gets advice; an item reached twice is checked once. Variants 70, 71.
  - Blank line inserted or removed, `end` deleted (a10, a10b, r2-honest 61): named as such; the first non-blank missing line is quoted; hidden-check namespace lines fold while the overlay fails. Variants 72, 73, 86.
  - Uncapped `#eval` output (a03): messages capped (the raw log went from 150 MB to 23 KB). The 4.6 GB the worker uses to build the value is Lean's own evaluation (the editor uses the same); a larger value now ends in the out-of-memory message below. Variant 74 (a 100,000-character value).
  - Out of memory (a11): "Lean ran out of memory while running the `#eval` at line 35; make the value smaller" (`Prove.stopMessage`, with `#guard` tests). Verified with `ulimit -v 16000000` and the `prove` binary (the `lake` shim itself cannot start threads under that limit). No selftest row: it needs the memory limit.
  - Parse error hidden (r2-honest 71, 56, 51): the "elaborated:" line shows the parse error, or Lean's own earlier explanation on its line; non-breaking and other invisible spaces are named in one line. Variants 75–77.
  - Policy on code that did not parse (r2-honest 53, 51): policy findings in a declaration with an error, or on a line check 3 or the statement lock refuses, are held back; "Unknown identifier `constructor`" gets "did you forget `by`?". Variant 78.
  - Term `have`, `suffices`, `let`, `(· …)` (r2-honest 06, 23, 24, 25, 01): term `have`/`suffices` count as introduced with the 04-04 tactics; `(· …)`, `let`, `protected`, `section`, `variable`, `open` are registered at their §4.3 lessons; the have/let/suffices sub-kinds are structural. Term `let` (02-06) still fails at 05-06 because the Essentials path skips 02-06 (§3.7 "every path"); the message names the paths and offers a term `have`. Variants 79–83.
  - Helper `sorry` (r2-honest 60): "`false_of_or` (line 20) still contains `sorry`, and `not_or_join` uses it" (line 20 is the helper's declaration line). Variant 84.
  - Leading dot (r2-honest 35): the resolved constant is named ("write the full name `Or.inl` instead of `.inl`"). Variant 52.
  - `@[simp]` on a helper (r2-honest 39): attributes are judged by name; `@[simp]`/`@[grind]` are always allowed inside a `helpers` region (§7.6); elsewhere the 10-01/10-03 schedule applies and the message names the helpers-region rule. The planted gate has no helpers region, so 39 still fails, as round 1 decided. Variant 87.
  - `section`/`variable` in a GAP (r2-honest 14): one syntax-lint message per line stating the §7.6 rule (`variable` is now refused in every GAP region); no policy line. Variant 88.
  - Mistyped item ID: "did you mean 05-gate?", or the item whose file has that name, or the chapter's IDs. Variant 89.

### Red-team round 3 fixes (grader) · 2026-11-29 · not yet committed

- Reviewer role: builder agent (grader fixer, round 3)
- Scope: the 14 round-3 findings in `tools/selftest/redteam/{r3-statement,r3-kernel,r3-engine,r3-honest}`; every repro was re-run before and after the fix (outputs kept in the session scratchpad). Files: `tools/Worker/EvalGuard.lean`, `tools/Grade/{Env,Cli,Statement,DefBody,Witness,Lint,Policy}.lean`, `tools/Prove/{Check,Ctx,Refine,Verdict}.lean`, `tools/Prove/Dev/Selftest.lean` (runner options `move`, `touch_worker`), `tools/selftest/README.md`, `tools/ARCHITECTURE.md`.
- [x] Behaviour matches AUTHORING §7.9, §7.10, §8.3 steps 5–6, §8.5 checks 5–9 and 12–16, §8.6 (cited per fix below).
- [x] Selftest rows: variants 91–111 and attack cases 54–56 (attacks fail, honest variants pass; 100 and 111 are honest). Rows 24, 59, 60 and attack cases 41, 51 follow the new behaviour: their learner code no longer runs, so they assert the dropped attribute or the refusal instead of the detected tampering. `./prove dev selftest`: 159 rows, 0 failing; lints clean; golden cases match. The whole r3-honest set (72 attempts) matches its `want`.
- [x] Lean behaviours relied on were run on 4.36.0 and are listed in tools/ARCHITECTURE.md section 7 (the rows' `IO.Process.exit 3` payloads exit a worker run without the guard and are stopped with `--skip-io` and `--deny-io`).
- [x] Output is normalised: no new message prints an absolute path (the planted-`Challenge.olean` message names `LEAN_PATH`, not the folder); lines of the appended part are no longer printed as learner lines.
- [ ] Line count: about 9,200 lines of engine Lean in `tools/` (about 8,000 without blank and comment lines), still over the 6,000-line Phase 0 limit.
- Notes, one line per finding (fixed unless said otherwise):
  - Forged `Std.Evil` import passes a `sorry` gate (r3-engine a02, critical): (1) the guard below stops the `#eval`; (2) the clean grader's search path is the toolchain first, then `LEAN_PATH`, then the workspace, and `Grade.loadProblem?` refuses, before importing anything, a `Challenge`/`Graded` found outside the workspace or a graded import that is missing from the toolchain or found in the workspace (check 5; simulated by writing `Std/Evil.olean`, rewriting `Graded.lean` and rerunning the worker: "the compiled file imports `Std.Evil`, which is not a module of Lean's library"); (3) any file in the workspace other than the workers' own, or a rewritten `Challenge.lean`/`Graded.lean`, fails check 6. Row 99 (the attack file).
  - `#eval unsafeBaseIO …` and pure-typed `@[implemented_by]` `#eval` (r3-engine a01, a03; r3-kernel k03, k04): `Worker.ioReach?` walks the evaluated term through the file's declarations and their `@[implemented_by]` targets and stops at an `unsafe` toolchain constant, `IO.RealWorld`, an IO-typed constant or a learner `@[extern]`; gates refuse, exercises skip with the warning. Root cause closed too: `@[implemented_by]`/`@[extern]` are dropped (warning) or refused with the declaration kept (gates), gates refuse `unsafe` declarations and elaborator attributes before they are added, and the term `unsafe`, `run_tac`, `by_elab` are refused, so `#guard`, `native_decide` and `Lean.reduceBool` run only the definitions as written. Rows 94–98, 111.
  - Worker rebuilt by another process (a04): on Linux the worker's change is not judged (the grader is `/proc/self/exe`); elsewhere a changed digest says "run the check again" without accusing the file, and the binary is deleted only when learner code also wrote to the workspace. Row 100 (`iso`, `touch_worker`).
  - Symlinked item file checked by path (a08): `absPath` resolves the link's folder, not its target, so the file is graded as 05-gate. Row 101.
  - `learner_defs` with another type or kind (r3-statement 02, 06, 09): "`isEven` must have the type `Nat → Prop` the starter gives; yours has the type `Nat → Bool`" (or "yours is an `inductive` type"); kills and locked statements that only changed with it are folded into one line naming the cause (`Grade.foldDefCaused`). Attack cases 54–56; case 41 follows the wording.
  - Learner names shadowing the hidden fragment (r3-statement 01): an appended identifier that resolved to a learner declaration the challenge does not have fails check 16 with the clash and its line, and replaces the inherited hidden-check and witness lines; lines of the appended part are not printed. The fragment itself still uses plain names (rewriting fragments with `_root_.` is an authoring choice left open). Row 91.
  - Starter or progress with an edited statement (r3-statement 04, 05): frame failures (overlay, check 3, 5, 6, 7, 8) make a starter-state file "not as expected: you changed the statement of `not_or_split` (line 11)", and a gap whose statement fails is "not done". Rows 92, 93.
  - Parse error mislabelled (r3-honest 59, 60, 30): only an earlier same-line error that explains the syntax replaces the parse error; parse errors show the column; hints for `\not` (editor input sequence) and `h(…)` (missing space). Rows 102, 103, 108.
  - Helper named like a later locked theorem, duplicate theorem (r3-honest 71, 70): one line says which line already declares the name; the statement-lock and `sorry` lines for it are dropped. Rows 104, 105.
  - "got error unclassified" (r3-honest 57, 58, 63, 64, 70, 73, 74): the verdict says "an error in your file (see the error above)", "a parse error: …", "unsolved goals …", "a proof that still has `sorry` (…)"; Lean 3 `assume` gets a hint. Rows 106, 107; row 59's regex follows the wording.
  - `admit` (r3-honest 52): one line on the `admit` line, "`admit` is a placeholder, like `sorry` …". The general check 12 wording keeps §8.5's "unknown to the course registry" and adds "(it is not a tactic this course teaches)". Row 109.
  - `grind` and classical axioms (r3-honest 79): the axiom line is printed once, names `grind` as its source and follows the policy lines. Row 110.
