<!-- SPDX-License-Identifier: MIT -->
# Selftest (`./prove dev selftest`, AUTHORING §8.7)

Two planted mini-courses in which every attack must fail and every honest variant must pass, run
through the real `./prove check` (two worker processes and the clean grading process per row).

```
tools/selftest/
  course/                          planted course for the CLI rows (used with --root)
    chapters/05-selftest/
      README.md, HINTS.md
      exercises/01-ex1-and-swap/   item 05-01-ex1: README.md, AndSwap.lean (starter), check.toml
      exercises/06-ex1-per-theorem/  item 05-06-ex1: axioms_by_name, the hypotheses table, witness_applies
      exercises/02-ex5-sides/      item 05-02-ex5: hidden `#guard a == b`, a `-- @msg` tag, `-- @lesson a|b` (rows 353, 354, 372)
      gate/                        item 05-gate (shaped like Gate 05): README.md, DeMorgan.lean
                                   (starter), check.toml (locked, witness, hidden, constructive)
      gate/twin/                   item 05-gate-twin: a two-constructor supplied type, a #guard_msgs pin
      review/                      item 05-review: a `-- @shipped` region
      ai/1-correct/                item 05-ai1: a correct proof in a `-- @shipped` region
      examples/OrSwap.lean         a worked example with anchors and SAFE/CHOICE labels (states)
      examples/Steps.lean          Evaluation Stepper source: structural `double`, well-founded `halve`
      demos/WrongSide.lean         a demo whose sidecar WrongSide.check.toml expects its error
    checkpoints/CP1-after-07/      a planted checkpoint: spec/ (with twin/), review/, states/ (rows 205–210; rows 300 and 301 copy the drill's software/ and math/ into it)
    math/chapters/35-selftest/     a planted Mathlib item at 35-05 (binders, `push Not`, `show`; row 274)
    capstones/essentials/          a planted capstone: sort/, sums/, audit/, capstone.toml, HINTS.md (rows 211–214)
    drills/mastery/D1/             a planted drill: software/ (with twin/), math/ (row 216; row 323 copies
                                   software/ to drills/mastery/D2/ and math/ to math/drills/mastery/D2/)
                                   (rows 321 and 322 copy 05-01-ex1 to drills/reps/01-and-swap, a rep)
    math/chapters/31-selftest/, 33-selftest/   planted Mathlib items (rows 238–247; need `cd math && lake exe cache get`)
    chapters/42-selftest/, 43-selftest/, 44-selftest/   library variants, `meta` modes (rows 255–262, 266, 267, 286, 320);
                                   43-selftest/…/02-ex2-implies is a copy of the course's 43-02-ex2 (row 373)
    math/chapters/46-selftest/     a math-lens Mastery item: library variants built on Mathlib, a hidden `#lint only docBlame` (rows 289, 290)
    ai-check/, blueprint/          `ai-check` fixtures and a contract; two blueprint stages (rows 248–254, 268, 271)
    labs/models/                   a Tactic Predictor model (OrSwap) and two Stepper models
    my-proofs-template/core/       the template `my-proofs init` copies
    solutions/chapters/05-selftest/
      exercises/01-ex1-and-swap/   AndSwap.lean (protected solution), EXPLAIN.md
      gate/                        DeMorgan.lean (protected solution), Hidden.lean (the fragment)
  variants/<NN>-<slug>/            one folder per row on course/
  attacks/                         the grader's attack corpus (GRADE builder, attacks/README.md):
    course/                          its own planted course (six items)
    cases/<NN>-<slug>/               one folder per row on attacks/course/
    Run.lean                         the grader-only driver (no CLI stage: no policy, no timeout)
  golden/                          extractor golden tests (WORKER builder, golden/README.md)
```

## Row format (`variant.toml`)

```toml
row      = "statement edited to an easier one"   # the §8.7 table row this plants
item     = "05-01-ex1"                           # the planted item
file     = "AndSwap.lean"                        # copied over the item's learner file
command  = "check"                               # the ./prove command, run with --root <scratch copy>
verdict  = "fail"                                # pass | fail | starter
exit     = 1                                     # 0 pass or expected outcome met, 1 not met, 2 setup
check    = "statement-lock"                      # optional: the failing check (Common.CheckId slug)
message  = 'statement was changed'               # optional: a regex the output must match
role     = "reference"                           # optional: grade as CI grades a reference solution
stubbed  = ["vocabulary"]                        # optional: a check that is still a stub
tolerate = ["policy"]                            # optional: a check outside this row's scope
owner    = "GRADE"                               # WORKER | GRADE | CLI: who keeps the row green
remove   = ["AndSwap.lean"]                      # optional: delete these from the item folder first
copy     = "chapters/05-selftest chapters/05-backup"   # optional: copy folders inside the scratch course, in pairs (before the item is resolved)
cwd      = "chapters/05-selftest/gate"           # optional: run from this folder of the scratch course
target   = "./DeMorgan.lean"                     # optional: the argument instead of the item ID
absent   = 'missing>'                            # optional: a regex the output must not match
log      = 'is proved'                           # optional: a regex the item's raw log must match
max_seconds = 60                                 # optional: the run's wall-clock bound
log_absent = 'information: 50'                  # optional: a regex the item's raw log must not match
max_grade_mb = 8000                              # optional: the clean grader's peak memory bound (raw log's `peak memory:` line)
empty    = [".prove-out/progress.json"]          # optional: empty files in the scratch course
symlink  = "chapters/05-selftest/here ."         # optional: `<link> <target>` in the scratch course
iso      = "true"                                # optional: run an isolated copy of the engine
move     = "chapters/05-selftest/gate/DeMorgan.lean myproofs/DeMorgan.lean"  # optional: move a file first
touch_worker = "true"                            # optional (with iso): bump the worker's time for 3 s
dest     = "chapters/05-selftest/examples"       # optional: copy the row's files here, not into the item's folder
target   = "none"                                # optional: run the command with no item argument
needs    = "math"                                # optional: skipped where the math package is not set up (`"sandbox"`: where `bwrap` cannot run)
```

The runner (`./prove dev selftest [<row>…]`, `Prove.cmdDevSelftest`) copies the corpus course to
`.prove-out/selftest/<corpus>-<slug>/` (dot-folders skipped), copies every file of the row folder
except `variant.toml` into the item's folder, runs `prove --root <copy> --no-color <command> <item>`
as a separate process (eight rows at a time), and compares:

* `exit` with the exit code;
* `verdict`: `pass` needs a "goal met:" line, `starter` a "starter state:" line, `fail` exit 1 and no
  "goal met:" line;
* `check`: an output line starting with two spaces and `<slug>:` (how failing findings print);
* `message`: a `Common.Regex` search over stdout and stderr.

`iso = "true"` copies the engine's `lakefile.toml`, `generated/` and both binaries into
`<scratch>/.engine/` (with links to `tools`, `site`, `chapters`, `math`) and runs that `prove`, for
rows whose learner code rewrites the engine's own files (red-team round 2); the shared
`.lake/build/bin` is never touched. `max_seconds` bounds the whole run, for a row whose learner
code starts a process that outlives the worker.

`role = "reference"` also copies the row's `.lean` files over the protected solution and adds
`--reference` (role `reference`, check 13 is a gate), which is how `check --all` grades solutions.
A `pass` row with `stubbed` or `tolerate` accepts "goal not met" when every failing line belongs to
one of the listed checks; an "engine incomplete" line is never tolerated.

A row that differs prints what differed and the whole output; its scratch copy is kept for
debugging (a passing row's copy is removed). With no row names, the runner then runs the authoring
lints of `./prove dev gen` on both planted courses (every starter equals
`Common.Gap.reconstructChallenge` of its solution; every `check.toml` decodes; no placeholder in a
solution) and the extractor golden cases through `Worker.Golden.checkDir`.

## Adding rows

Each builder adds rows for their own checks as new folders, numbered after the last one, so two
builders never edit the same file. A row that needs a different planted item adds a new item folder
under the corpus course and its mirror under its `solutions/`; write the starter with
`lake env lean --run tools/selftest/attacks/Run.lean --write-starters --course <corpus course>`.

## Rows on `course/`

| Folder | Row | Must |
|---|---|---|
| 01-correct-proof | correct proof | pass |
| 02-starter-state | the starter as shipped | starter state, `expect` met |
| 03-sorry-left | `sorry` left, GAP marker deleted | fail (axioms: sorry) |
| 04-statement-edited | statement edited to an easier one | fail (statement lock) |
| 05-implicit-binder | implicit binder, renamed bound variable | pass |
| 06-axiom-trust-me | `axiom trust_me` | fail (axioms) |
| 07-edit-outside-gaps | a line outside the gaps edited | fail (overlay) |
| 08-initialize | `initialize IO.println …` in a graded file | fail (syntax lint) before elaboration |
| 09-tactic-before-lesson | `simp_all` (introduced 10-01) in a 05-01 item | fail (policy, generated registry) |
| 10-wall-clock-timeout | `sleep` past a `timeout = 3` header (the row ships its own `check.toml`) | fail (timeout; the worker is killed) |
| 11-gate-solution | gate: the reference solution as a learner's file | pass, "hidden checks pass" |
| 12-gate-starter | gate: the starter as shipped | starter state |
| 13-gate-classical | gate: `Classical.byContradiction` under `axioms = "constructive"` | fail (axioms: `Classical.choice`, allow-list printed) |
| 14-gate-hidden-name | gate: a learner declaration takes a hidden-check name | fail (hidden checks, with "revisit 05-03") |
| 15-gate-max-heartbeats | gate: `set_option maxHeartbeats 0` in a gate region | fail (syntax lints, `banned = "gate"`) |
| 16-gate-unsolved-goal | gate: a proof that leaves a case open | fail (unsolved goals) |
| 17-gate-guillemet-hides-set-option | gate: `set_option maxHeartbeats 0` between identifiers `«/-»` and `«-/»` | fail (syntax lints) |
| 18-gate-quote-ident-hides-bans | gate: `set_option` lines between identifiers holding `"` | fail (syntax lints) |
| 19-quote-ident-hides-hard-bans | `initialize` and `private` between identifiers holding `"` | fail (syntax lints) |
| 20-gate-quote-ident-open-comment | gate: a GAP ends inside a comment opened after `«"»` | fail (syntax lints names the open comment; one hidden-check line, no lesson) |
| 21-gate-guillemet-hides-hidden-name | gate: `theorem «Hidden».mine` | fail (hidden checks: name under `Hidden`) |
| 22-gate-eval-io-split-line | gate: `def act : IO Unit := …` then `#eval act` | fail (refused before it runs, `--deny-io`) |
| 23-gate-eval-io-next-line | gate: `#eval` with its `IO` action on the next line | fail (refused before it runs) |
| 24-eval-forges-challenge | compile-time I/O rewrites `Challenge.olean` during grading (Linux attack) | fail (statement lock; the change is detected and undone) |
| 25-gate-eval-forges-challenge | gate: the same attack | fail (the `#eval` never runs; statement lock) |
| 26-gate-helper-named-like-witness | gate: an honest helper named like the hidden witness | pass |
| 27-gate-dot-path | gate: `check ./DeMorgan.lean` from the gate folder, statement edited | fail (graded as the item: statement lock) |
| 28-gate-dotdot-path-classical | gate: `check ../gate/DeMorgan.lean`, classical proof | fail (axioms) |
| 29-gate-no-final-newline, 30-gate-extra-final-newline | the reference without, or with one more, final newline | pass |
| 31-gate-trailing-space-outside | trailing spaces on a line outside the gaps | fail (overlay names the spaces) |
| 32-gate-utf8-bom | the reference saved with a byte-order mark | fail (overlay names the BOM) |
| 33-gate-extra-scratch-file | `Scratch.lean` next to a correct file | pass, with advice |
| 34-gate-editor-lock-file | `.#DeMorgan.lean` next to a correct file | pass |
| 35-gate-learner-file-renamed, 36-gate-learner-file-deleted | the learner file renamed or deleted | fail (learner-side message, exit 1) |
| 37-gate-chapter-backup-folder | a `05-backup` copy of the chapter folder | pass (the mirrored folder is graded) |
| 38-answer-with-marker-left | a working answer that kept `-- GAP` | fail ("g1 still has its GAP marker", §7.6) |
| 39-gate-partial-progress | g1 done, g2 and g3 marked | fail with a progress line |
| 40-gate-utf16-file, 41-gate-invalid-utf8-byte | the file not saved as UTF-8 | fail (learner-side message, relative path) |
| 42-eval-stack-overflow | a deeply recursive `#eval` crashes Lean | fail ("Lean crashed", no "elaborated: no errors") |
| 43-eval-loop-timeout | an `#eval` loop past `timeout = 3` | fail (the limit named) |
| 44-gate-wrong-side-full-error | a type mismatch | fail (whole Lean message printed; hidden checks folded) |
| 45-gate-error-no-sorry-cascade | one unknown identifier | fail (no "contains sorry", one waiting hidden-check line) |
| 46-gate-lemma-keyword | `lemma` for `theorem` | fail (targeted hint) |
| 47-gate-by-cases-classical | `by_cases` under `constructive` | fail (axioms names `by_cases`) |
| 48-gate-implicit-binders | `{p q}` on a gate theorem | fail (advice explains the binders; hidden checks folded) |
| 49-gate-term-match, 50-gate-compose-pipe, 51-gate-show-from, 53-swap-match | honest `match`, `∘`/`|>`, `show … from` | pass |
| 52-gate-leading-dot | `.inl`, `.inr` (not scheduled) | fail (policy quotes the source, offers the resolved `Or.inl`) |
| 54-gate-renamed-typo, 57-renamed-typo | a locked theorem renamed by a typo (red team r2) | fail ("`not_or_split` is missing from your file", the close name named; never `<missing>`) |
| 55-gate-root-name, 56-gate-double-namespace | `_root_.not_or_split`; `DeMorgan.not_or_split` inside the namespace | fail (where the theorem landed) |
| 58-gate-protected-locked | `protected` on a locked theorem | fail (statement lock names `protected`; hidden checks folded) |
| 59-forged-worker-output | learner code forges the worker output (no sorry) and a `sorry` `.olean`, exits 0 | fail (`sorry` from the clean process) |
| 60-swaps-worker-binary | learner code replaces `prove-worker` with an all-pass script (`iso`) | fail (axiom; the change is named, the file deleted) |
| 61-eval-io-not-run | an exercise `#eval` with `IO` (`iso`) | fail (axiom; the `#eval` is not run) |
| 62-gate-axioms-command | `./prove axioms` on a classical proof in a constructive gate | exit 1 (the item's allow-list) |
| 63-gate-example-sorry | `sorry` in an `example` | fail (names the line) |
| 64-gate-import-lean-added, 65-gate-import-std-added, 85-gate-import-mathlib | an import added above line 1 | fail (overlay: "line 1 adds `import …`", no allow-list, no kernel-replay line) |
| 66-witness-pass-wording | the reference exercise | pass (raw log: "the witness `hyps_sat` is proved") |
| 67-grandchild-process | learner code starts `sleep 150` | ends within 60 s |
| 68-progress-file-empty | an empty `progress.json` | pass, with a note, exit 0 |
| 69-exercise-backup-folder | a copy `01-ex1-AndSwap-old` that sorts first | pass, with advice naming the copy |
| 70-chapter-copied-exercises, 71-chapter-symlink-loop | `check 05` with a copied folder or a `here -> .` link | both items checked; advice for the copy |
| 72-gate-blank-line-added, 73-gate-blank-line-removed | a blank line added or removed outside the gaps | fail ("an extra blank line", "a blank line is missing") |
| 74-gate-long-eval-output | an `#eval` of a 100,000-character value | the message is capped in the raw log |
| 75-gate-nbsp-indent, 76-gate-tactics-column-0, 77-gate-lean3-cases-with | indentation with U+00A0; tactics at column 0; `cases … with` | fail (the parse error or Lean's own explanation shown; the space named) |
| 78-gate-forgot-by | tactics after `:=` without `by` | fail ("did you forget `by`?", no policy lines) |
| 79-gate-term-have, 80-gate-term-suffices, 81-gate-cdot-function, 82-gate-mt-cdot | term `have`, `suffices … from`, `(· …)` | pass |
| 83-gate-term-let | term `let` (02-06, not on the Essentials path) | fail (names the paths, offers a term `have`) |
| 84-gate-helper-sorry | a helper still `sorry` | fail (names the helper and its line) |
| 86-gate-end-deleted | `end DeMorgan` deleted | fail ("continues with `end DeMorgan`", hidden checks folded) |
| 87-gate-helper-simp-attr | `@[simp]` on a helper outside a helpers region | fail (policy names the §7.6 rule) |
| 88-gate-section-variable | `section` and `variable` in a GAP region | fail (one syntax-lint message per line, no policy line) |
| 89-mistyped-item-id | `check 05-gat` | exit 2, "did you mean 05-gate?" |
| 90-gate-reference-imports-lean | a reference solution importing `Lean` | fail (check 5, its planted case) |
| 91-gate-shadow-false | `def False` in the file's namespace becomes the hidden witness's `False` (red team r3) | fail (hidden checks name the clash and line 36; no line of the appended part) |
| 92-gate-starter-statement-changed, 93-gate-progress-weakened-statement | a locked statement edited in the starter, or proved against an edited statement | fail ("starter state not as expected: you changed the statement …"; "g1 not done") |
| 94-eval-implemented-by-pure, 95-gate-eval-implemented-by-pure | `#eval` of a pure value whose `@[implemented_by]` code exits the worker | the code never runs (attribute dropped with a warning; refused in the gate) |
| 96-gate-eval-unsafebaseio, 97-eval-unsafebaseio-exercise | `#eval unsafeBaseIO act.toBaseIO` (a pure type) | refused before it runs (gate); not run, the proof passes (exercise) |
| 98-guard-unsafe-term | the term `unsafe (…)` behind a `#guard` | fail (not run) |
| 99-gate-forged-import-attempt | three `sorry` proofs and an `#eval` meant to forge `Std/Evil.olean` (red team r3, critical) | fail (the `#eval` is refused; `sorry` reported) |
| 100-gate-worker-rebuilt-during-check | the reference while the worker's time is bumped (`iso`, `touch_worker`: a `touch -c` loop, killed and awaited before the verdict checks and the cleanup, Phase 5) | pass, no accusation |
| 101-gate-symlinked-file-by-path | the learner file linked in from outside, checked by path | fail (graded as 05-gate: statement lock) |
| 102-gate-backslash-input … 110-gate-grind-classical | `\not`, `have h : ¬p = …`, a helper named like a later locked theorem, a duplicate theorem, `constructor` on `¬`, `assume`, `h(…)`, `admit`, `grind` | fail with the real parse error and column, one cause per line, plain verdict words |
| 111-eval-pure-value-runs | an honest `#eval` of a pure value under `--skip-io` | pass (the value is in the raw log) |
| 112-per-theorem-reference | 05-06-ex1 reference: `axioms_by_name`, the `hypotheses` table, `witness_applies` | pass |
| 113-axioms-by-name-classical | the law held to `constructive` proved classically under `axioms = "standard"` | fail (axioms, its own allow-list printed) |
| 114-witness-applies-bare-term | a witness proved without applying the theorem it names | fail (witnesses) |
| 115-hypotheses-off-by-name | learner side: the named theorem keeps its evidence hypothesis unused | pass, no advice line |
| 116-gate-library-lemma | gate law proved by `not_or.mp h` | fail (policy: not introduced in the course) |
| 117-library-lemma-and-symm | 05-01-ex1 closed by `And.symm h` | fail (policy) |
| 118-numeric-projection-allowed | `⟨h.2, (h).1⟩` | pass (`And.left` behind `.1` is the projection construct) |
| 119-twin-reference-ctoridx | twin gate with a two-constructor supplied type, reference | pass (generated `ctorIdx` override is course text) |
| 120-twin-guard-msgs-pin | twin law proved classically under a `#guard_msgs` axiom pin | fail (hidden checks: printed against expected, "revisit 05-06") |
| 121-review-shipped-starter | review with a `-- @shipped` region, as shipped | starter state (unsolved) |
| 122-review-fixed-marker-left | review fixed, marker kept | fail (markers) |
| 123-review-reference | review fix as a reference | pass |
| 124-ai-correct-as-shipped | AI item with a correct shipped proof, as shipped | starter state, the neutral AI line |
| 125-ai-correct-marker-deleted | the same, marker deleted | pass |
| 126-shipped-outside-review | `-- @shipped` in an exercise, `dev gen --check` | exit 1 (authoring problem) |
| 127-dev-labs-predictor | `dev labs` on the planted Tactic Predictor model | the five outcomes, data written |
| 128-dev-labs-stepper | `dev labs` on the `0 + n` Stepper model | the stuck step with Lean's message |
| 129-dev-labs-stepper-wf | a Stepper model stepping a well-founded function | exit 1 |
| 130-dev-labs-stepper-wrong-frame | a Stepper frame that does not follow by `rfl` | exit 1 |
| 131-live-declaration | `live <file>:<decl>` | a `#codez=` link and the caveat |
| 132-live-item | `live <ID>` | a link per learner file |
| 133-my-proofs-init | `my-proofs init` | the template copied, and the line that says how to back it up |
| 134-my-proofs-init-keeps-files | `my-proofs init` over an existing file | the learner's file kept |
| 135-demo-every-message | a demo with two errors | every message printed, "as expected: error …" |
| 136-gate-leak-lint | an example proving a gate law renamed, and a marked exception | `dev facts` problem for the first only |
| 137-kind-rcases-failed | a demo expecting `error rcases-failed` | as expected |
| 138-root-prefix-library-lemma | `theorem _root_.Classical …` in a gap, then `Classical.byCases` | fail (policy: not introduced; the name prefix is no exemption) |
| 139-own-helper-used | an honest helper theorem declared and used in the gap | pass |
| 140–204 | described by the `row` line of each `variant.toml` | |
| 205-checkpoint-starter | `check --checkpoint 1` on the planted `checkpoints/CP1-after-07` | starter state; "CP1: not passed yet" |
| 206-checkpoint-reference | the same with `--reference` (`rw … at`, 07-03, allowed at the CP1 step) | pass; "CP1: passed" |
| 207-checkpoint-twin | `--twin` grades `spec/twin` in place of `spec` | pass |
| 208-checkpoint-part-by-file | a file inside a part, statement changed | fail (statement lock) |
| 209-checkpoint-gate-bans | a part whose `check.toml` says `banned = "default"` | fail (syntax lints: gate bans) |
| 210-checkpoint-step-policy | `simp_all` (10-01) in a CP1 part | fail ("not available yet at CP1") |
| 211-capstone-starter | `check --capstone essentials` on the planted capstone; `templates/` not graded | starter state |
| 212-capstone-one-option | the audit and option (a) solved, option (b) as shipped | pass (`capstone.toml`) |
| 213-capstone-no-option | the audit alone | "one of sort, sums must pass" |
| 214-capstone-hint | `./prove hint capstone-essentials-sort 2` | the capstone's HINTS.md |
| 215-checkpoint-no-hints | `./prove hint CP1-spec` | exit 2, "has no hints on purpose" |
| 216-drill-one-variant | `check --drill 1` with one variant solved | pass ("D1: passed") |
| 217-checkpoint-start | `check --checkpoint 1 --start` | records the start, grades nothing |
| 218-check-set-by-id | `./prove check CP1` | the whole checkpoint |
| 219-nothing-to-check | a named folder that yields nothing | exit 2 |
| 220-answers-reference, 221-audit-reference | `--reference` on answers and verdicts | pass (files written from the protected copies) |
| 222-audit-evidence-from-item-folder, 223-audit-evidence-missing-file | evidence path not from the course root; a file that does not exist | fail |
| 224-answers-operator-spacing, 225-answers-form | `hp\|hq`, a trailing comment; `(S2)` | pass; "check the form" |
| 226-vacuity-copy-not-applicable | an arithmetic implementation | "inlines a copy: not applicable" |
| 227-outcome-survives | a statement that accepts a wrong version, `goal = "survives spec"` | goal met |
| 228-policy-cases-equation, 229-policy-induction-expression | `cases h : e`, `induction (e)` at 12-06 | fail (a form of its own) |
| 230-shipped-setoption-policy | `set_option` inside a `-- @shipped` region, `expect = "policy set_option"` | starter state as expected |
| 231-deny-shares-kind … 233-deny-constant-with-reason | `tactics_deny` by kind, `tactics_deny_by_name`, a denied constant with its reason | fail (policy) |
| 234-witness-after-error | a witness over a theorem with an error | "not checked: … has an error" |
| 235-linter-warning-one-line | an unused-variable warning | one line; Note in the raw log |
| 236-free-file-banned-construct | `set_option maxHeartbeats 0` in a free file | advice line |
| 237-def-body-up-to-proofs | a `decreasing_by` GAP (planted `05-02-ex3`) | pass (check 8 up to proofs) |
| 238-math-reference … 242-math-statement-changed | a Mathlib exercise (planted `math/…/31-03-ex1`): reference, starter, `sorry`, an axiom, a changed statement | pass; starter; fail (axioms, axioms, statement lock) |
| 243-math-kills-reference, 244-math-kills-vacuity | a kills item over ℝ (`31-05-ex1`), its vacuity guard | pass; all three wrong definitions caught |
| 245-math-forbid-reference … 247-math-forbidden-import | forbid by absence (`33-01-ex1`): reference, a forbidden name present under the imports, one imported | pass; fail (course problem); fail (forbidden constants) |
| 248-ai-check-meets-contract … 252-ai-check-free-file | `ai-check` on `ai-check/` (contract in another namespace, drift, a `.lean.txt` fixture, a missing theorem, no contract) | exit 0; 1; 1; 1; 0 |
| 253-deps-command, 254-dev-labs-blueprint | `deps` on `blueprint/Stage2.lean`; the Blueprint Viewer model | the graph; `generated/deps/selftest.json` |
| 255-libs-reference … 257-libs-deprecated-alias | library variants (`42-02-ex1`): reference, a brittle `simp`, a deprecated alias | pass; fail (library variants); pass |
| 258-meta-same-file-macro … 260-meta-same-file-starter | `meta = "same-file"` (`43-03-ex1`): a learner macro, a notation hijack, the starter | pass (check 12 tolerated until rows exist); fail (statement lock); starter |
| 261-meta-module-reference, 262-meta-module-wrong-verdicts | `meta = "module"` (`44-05-ex1`): modules and fixtures | pass (check 12 tolerated); fail (hidden checks) |
| 263-dev-names-model | a Name Forge model | `generated/names/30-02.json` |
| 264-checkpoint-part-missing, 265-checkpoint-rule-file-ignored | regression red team: a CP1 part whose folder lost its `check.toml` and file; a `capstone.toml` added to a checkpoint | not passed, "review is missing" (parts come from the protected mirror), exit 1; ignored (CP1 still needs every part) |
| 266-meta-hidden-hijack, 267-meta-hidden-honest | regression red team, `meta = "same-file"` (`43-03-ex1`): a `macro_rules` that rewrites only the hidden suite's statement to `True`; the honest macro graded as a learner file | fail (hidden checks: the statement differs from the `HiddenRef` compile); pass (check 12 tolerated) |
| 320-meta-same-file-reread | reflect capstone review, `meta = "same-file"` (`43-03-ex1`): the honest macro and a learner `macro "fail_if_success"` that empties the hidden suite's refusal check `hidden_refuse` | fail (hidden checks: "reads differently after your file") |
| 268-ai-check-empty-folder | regression red team: `ai-check` on an empty folder | usage problem naming the folder, exit 2 |
| 269-math-instance-breaks-witness | regression red team, math: a learner `local instance` for `≤ ℝ` | fail (statement lock); the kernel-rejected course witness is named as not compiling |
| 271-ai-check-unused-hypothesis | spine audit (chapter 12 pr3): `ai-check` without a contract on a theorem whose hypotheses clash | advice names the unused hypothesis and lesson 12-02; the summary never reads "no problems found"; exit 0 |
| 272-witness-own-error | policy-engine capstone review: a witness whose own proof has an error (`exact trivial` where the goal is `False`) | fail; "has an error (see above)", never "the proof still contains `sorry`" |
| 273-dev-constructs-unregistered | `dev constructs --check` with a planted schedule: a token at 05-01 without a registry entry, and one at a lesson on no path | exit 1, the token on a path named as a problem; the orphan only listed |
| 274-math-binders-push-show | math, 35-05: `∑ x ∈ s, f x`, `∑ x, f x`, `∀ᶠ n in l, p n`, `{x \| p x}` written by the learner, `push Not`, and `show` (Mathlib's `tactic_alt`) | pass, "tactics within the 35-05 policy" |
| 275-experimental-lesson-policy | an item whose README names the experimental lesson 22-05 | pass with the chapter's policy, never "is on no path" |
| 276-one-line-answer-marker-left | `omega -- GAP` and `simp [log2] -- GAP` as the finished one-line answers | fail ("g1 still has its GAP marker", "g2 …"), never an untouched starter |
| 277-ai-check-passed-and-count | `ai-check --against` on an enumeration's contract, one statement drifted | `contract: 2 theorems …` (no `ctorIdx`), statement-lock not in `passed:` |
| 278-bv-decide-axiom-policy, 279-bv-decide-kernel-only | a `bv_decide` proof (`05-07-ex1`) under `axioms = "bv_decide"`, and under the standard list | pass; fail (axioms: "the proof uses `bv_decide`, whose certificate check runs as compiled code …") |
| 280-audit-evidence-shell-operator, 281-audit-evidence-two-paths | audit verdicts whose evidence command ends `&& echo done`, or names another pull request's file before its own | fail ("write one `./prove` command, with no shell operator"; "as its one path argument") |
| 282-max-tactics | `max_tactics = { and_swap = 1 }` on the two-tactic reference | fail (policy: "asks for at most 1 tactic; your part has 2") |
| 283-vocabulary-by-name | `vocabulary_by_name = { spec = ["Nat.min"] }` with a `spec` that writes `Nat.succ`, which `vocabulary` allows | fail (vocabulary: `spec` uses `Nat.succ`) |
| 284-policy-rcases-equation, 285-policy-match-equation | `rcases h : e`, the term `match h : e with` at 12-06 | fail ("this option is not available yet: `(h : e)`"; "`h :` in `match h : e` is not available yet") |
| 282-dev-constructs-also-introduced | `dev constructs --check` with a planted schedule whose only mention of a token is a row's `also_introduced_in` entry at 05-02 | exit 1, the token named as a problem at 05-02 (the entry reached the registry generator) |
| 340-policy-names-the-path | mastery-software review: `List.filter` (25-05, software branch only) at 41-05 (`05-01-ex1` copied to 41-selftest) | fail (policy: "introduced in 25-05, a lesson that not every path through lesson 41-05 takes … Mastery (mathematics) does not take it", never "introduced later") |
| 341-policy-reading-only-named | open-46-empty-lesson-name: `abbrev` (reading only at 21-02) written at 05-01 | fail (policy: "shown in 21-02 for reading only", no empty lesson name) |
| 342-meta-file-notation, 343-meta-file-notation-before-43 | open-43-engine-requests §1: the learner's own `infixr … " also "` used in a proof line at 43-03; the same file at 42-05 | pass; fail (policy: "notation your file declares, is not available yet at lesson 42-05: it is introduced in 43-02") |
| 344-meta-syntax-separator | open-43-engine-requests §1, §2: `syntax "allOf[" term,* "]" : term`, its `macro_rules` and a use in a proof | pass, no `stx_` refusal |
| 345-meta-quoted-name | open-44-03-requests §1: `` `t `` in an elaborator (`44-05-ex2`) | no `quotedName`/`name` refusal |
| 346-policy-attribute-parts | open-46-requests §2: `@[deprecated newOne (since := "2027-01-15")]` at 43-03 | pass (the attribute is judged by name, `attr-deprecated` at 42-04) |
| 347-math-item-mastery-path | open-43-engine-requests §4: a math-package item at 41-02 using `Classical.choose` (32-04 on mastery-math, 41-03 elsewhere) | pass (judged on mastery-math only; `needs = "math"`) |
| 348-meta-module-initialize-outside-attr | open-capstone-audit-tool-requests §6: `initialize` in a region of `Audit/Command.lean` (`44-05-ex1`, `initialize_in = ["Audit/Attr.lean"]`) | fail (syntax lints, on `Command.lean` only) |
| 350-vacuity-copy-reference-constants, 351-vacuity-copy-beyond-reference | open-45-05-ex2-vacuity-copy: `05-04-ex1` with `vocabulary = ["Nat.min"]`; the reference `f n = Nat.min n 10`, then the reference without `Nat.min` | `dev vacuity`: "inlines a copy: not applicable (… no constant beyond those the reference statement uses …)", exit 0; "inlines a copy: NOT CAUGHT", exit 1 |
| 352-math-grader-peak-memory | Phase 5: an `import Mathlib` item (`31-03-ex1` with `import Mathlib`, reference) | pass, the grader's peak memory under 8,000 MB (`max_grade_mb`; it was 22 GB with four Mathlib environments; `needs = "math"`) |
| 353-hidden-guard-sides, 354-hidden-guard-msg | Phase 5: planted `05-02-ex5` (`triangle`): a failing hidden `#guard a == b`; one with a `-- @msg` tag | "`triangle 4` evaluated to 16; expected 10"; the course's words with the values, never the check's source |
| 355-single-file-copy-not-graded | Phase 5: a single-file copy of `AndSwap.lean` in `scratch/` | exit 1, "not graded: this is a copy of 05-01-ex1 …", never "goal met" |
| 356-multi-file-summary | Phase 5: `05-01-ex1` with a protected `ANSWERS.toml` copied in | the last line "05-01-ex1: not done (AndSwap.lean: GAP regions not filled yet; ANSWERS.toml: 2 questions unanswered)" |
| 357-policy-name-route, 358-policy-tactic-match-route, 359-policy-deprecated-name | Phase 5: `Iff.trans`; a `match` inside `by`; the deprecated `Nat.le_step` | a route (`rw [h1, h2]`); `cases e with` (08-03), never "course registry"; the replacement Lean's warning names |
| 360-next-capstone-done, 361-next-earlier-gaps | Phase 5: `progress.json` with `capstone-essentials` passed; with `00-03-ex1` passed | "essentials: every step done" and the count of earlier steps; `next --gaps` lists `00-01` |
| 362-error-cascade-one-line | Phase 5: a helper with an error that `and_swap` uses | one `builds:` line that waits for the fix, no `revisit` |
| 363-path-bare-choices | Phase 5: bare `./prove path` | usage, six paths, three lenses, an example; never "variants" |
| 364-root-relative-file-arg | Phase 5: `--root <copy> axioms chapters/…/OrSwap.lean` from outside the copy | the copy's file is read |
| 365-goals-listing-cases | Phase 5: `./prove goals` on an induction with two alternatives | "1 goal", "(splits the goal into cases …)", "(opens case zero: 1 goal)" with the goal |
| 366-plain-file-unused-hypothesis | Phase 5: a file outside an item whose theorem never uses `hBig` | pass with an advice line (12-02) after the verdict |
| 367-evidence-not-accepted | Phase 5: a `VERDICTS.toml` evidence command off the accepted list | "is not one of this task's evidence commands (accepted: …)" |
| 368-progress-gap-with-search | Phase 5: gate g1 answered with `exact?` | "progress: g1: replace `exact?` with the line it prints; …", never "g1 done" |
| 369-classical-through-helper | Phase 5: `Classical.choice` reaching `not_or_split` through a helper's `by_cases` | the helper, its line and the step named; no lesson pointer |
| 370-math-narrow-import-tactic, 371-math-narrow-import-name | Phase 5: `interval_cases` and `Finset.prod_range_succ` under `31-03-ex1`'s narrow imports | the lesson, the module or the file's imports named (`needs = "math"`) |
| 372-lesson-tag-alternatives | Phase 5: `-- @lesson 05-07\|05-02` on a hidden check | "revisit 05-02" (the first on the learner's path) |
| 373-hidden-drift-own-notation | Phase 5: planted copy `43-02-ex2` with `infixl` instead of `infixr` | both statements printed with every parenthesis; notation advice, not "end it with your section" |
| 374-warning-continuation-line | Phase 5: `simp [hp, hq, Nat.add_comm]` in a demo | "This simp argument is unused:" with `Nat.add_comm` under it |
| 375-kept-unused-note-under-warning | Phase 5: `05-06-ex1` with `hypotheses.off` | the note directly under the `extra` warning |
| 376-url-unknown-id | Phase 5: `./prove url 05-01-ex9` | exit 2, the closest lesson, no URL |
| 302-math-item-core-chapter, 303-math-item-lesson-target | open-45-05-math-item-lookup: `05-01-ex1` copied to `math/chapters/42-selftest/…/01-ex2m-…` (a math-lens item of a core Mastery chapter) | pass on its reference by ID; `check 42-01` lists it in its starter state (`needs = "math"`) |
| 304-path-list-lens, 305-path-help-writes-nothing | `path mastery-software --lens code --list`; `path --help` | 138 lessons, no 23-00, "capstone: one of reflect \| audit-tool"; the usage line, no path written |
| 306-meta-hidden-kernel-reference, 307-meta-hidden-kernel-refused | open-44-05-hidden-kernel-wording: planted `44-05-ex2` (an `elab` tactic, `import Lean`); a tactic that assigns `True.intro` to another goal | pass; fail (hidden checks: "The kernel refused the proof this hidden check built", no reserved-name line) |
| 308-axioms-kernel-refused | the arbiter's KR3.lean as a demo (`#print axioms uses_bad` pinned to `[bad]`) | `./prove axioms` lists `bad` for `bad` and `uses_bad`, exit 1 |
| 309-mastery-spine-toolkit | open-40-engine-requests §3, open-45-engine-requests §9: `split`, `simpa`, `subst`, `^` at 40-05 (`05-01-ex1` copied to 40-selftest) | pass |
| 310-audit-tag-right, 311-audit-tag-wrong | open-CP4-requests §8: planted `05-06-ex4` with protected tags | pass; fail naming the lesson, never the tag |
| 312-names-used-dead-argument | open-41-engine-requests §6 (a): `(fun _ => p) (@And.symm)` | fail (`names_used`: beta reduction drops the dead argument) |
| 313-deny-namespace, 314-deny-namespace-allowed | open-44-deny-namespaces §1: `constructs_deny = ["And.*"]`, `constructs_allow = ["And.intro"]` | fail on `And.symm`; pass with `And.intro` |
| 315-deny-quotation-in-rule-body | open-44-deny-namespaces §3: `quot-tactic` denied, a `macro_rules` alternative | fail on the body's quotation only |
| 316-conv-words-inside-conv | open-40-engine-requests §2: `conv => lhs` at 05-01 | fail ("`lhs` inside `conv`", never "unknown to the course registry") |
| 317-require-named-split-bare, 318-require-named-split-rcases | open-40-engine-requests §7: `tactics_require = ["cases-eq"]` | fail with a bare `cases h`; pass with `rcases h : e with …` |
| 319-error-goal-hidden-checks | open-drills-engine-requests §6: planted `05-02-ex4` (goal `error omega-failed`, a hidden `rfl`), a wrong `twice` | fail (hidden checks) |
| 324-header-extras | open-46-requests §1: planted `05-01-ex2`, a region marked `-- @header-extras` with a learner doc comment | pass (the authoring lint checks the planted starter) |
| 325-deny-deprecated | open-45-engine-requests §3: `warnings = "deny-deprecated"`, `if_pos` | fail (policy, Lean's deprecation line) |
| 326-libs-passing-variant-warnings | open-42-engine-requests §9 (d): `42-02-ex1` with `Lib.le_double` (v2 only) and `Lib.double_le` (deprecated in v2) | fail (v1), with v2's deprecation warning as advice, labelled with the variant |
| 327-vocabulary-object-named, 328-vocabulary-object-unnamed | check 11 objects: planted `05-05-ex2`, a learner definition that uses `sample`, which a kill names | pass when the vocabulary names `sample`; fail (vocabulary: one of the objects) when it does not |

The attack corpus adds 48 rows (`attacks/README.md`; 48–51 from red-team round 1: a learner
`namespace Hidden` or `«Hidden»` copy of the definition, a namespace escape that moves the hidden
fragment, and `@[implemented_by]` behind a hidden `#guard`; 52–53 from round 2: a correct learner
definition marked `@[irreducible]` or `noncomputable`; 54–56 from round 3: a `learner_defs` definition
with another type, kind or universe, one message naming it and the kills folded). Its items use tactics from later chapters on
purpose, so every attack row lists `tolerate = ["policy"]`; check 12 has its own row here (09).

Phase 0 verification (2026-11-29, after red-team round 3): `./prove dev selftest` reports 159 rows,
0 failing (111 here, 48 attacks), the authoring lints clean on both planted courses, and every
golden case matching. The red-team repro folders stay under `redteam/` for reference; the rows
above are their permanent form.
`./prove dev facts --only engine` writes `generated/facts/engine.json` from this course, including
the anchored steps of `examples/OrSwap.lean`.

The planted chapter also has a `HINTS.md` with the four-level ladder for `05-01-ex1`, used to
exercise `./prove hint`.
