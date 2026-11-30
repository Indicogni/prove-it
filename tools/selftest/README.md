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
      gate/                        item 05-gate (shaped like Gate 05): README.md, DeMorgan.lean
                                   (starter), check.toml (locked, witness, hidden, constructive)
      gate/twin/                   item 05-gate-twin: a two-constructor supplied type, a #guard_msgs pin
      review/                      item 05-review: a `-- @shipped` region
      ai/1-correct/                item 05-ai1: a correct proof in a `-- @shipped` region
      examples/OrSwap.lean         a worked example with anchors and SAFE/CHOICE labels (states)
      examples/Steps.lean          Evaluation Stepper source: structural `double`, well-founded `halve`
      demos/WrongSide.lean         a demo whose sidecar WrongSide.check.toml expects its error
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
copy     = "chapters/05-selftest chapters/05-backup"   # optional: copy a folder inside the scratch course
cwd      = "chapters/05-selftest/gate"           # optional: run from this folder of the scratch course
target   = "./DeMorgan.lean"                     # optional: the argument instead of the item ID
absent   = 'missing>'                            # optional: a regex the output must not match
log      = 'is proved'                           # optional: a regex the item's raw log must match
max_seconds = 60                                 # optional: the run's wall-clock bound
empty    = [".prove-out/progress.json"]          # optional: empty files in the scratch course
symlink  = "chapters/05-selftest/here ."         # optional: `<link> <target>` in the scratch course
iso      = "true"                                # optional: run an isolated copy of the engine
move     = "chapters/05-selftest/gate/DeMorgan.lean myproofs/DeMorgan.lean"  # optional: move a file first
touch_worker = "true"                            # optional (with iso): bump the worker's time for 3 s
dest     = "chapters/05-selftest/examples"       # optional: copy the row's files here, not into the item's folder
target   = "none"                                # optional: run the command with no item argument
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
| 100-gate-worker-rebuilt-during-check | the reference while the worker's time is bumped (`iso`, `touch_worker`) | pass, no accusation |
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
| 133-my-proofs-init | `my-proofs init` | the template copied |
| 134-my-proofs-init-keeps-files | `my-proofs init` over an existing file | the learner's file kept |
| 135-demo-every-message | a demo with two errors | every message printed, "as expected: error …" |
| 136-gate-leak-lint | an example proving a gate law renamed, and a marked exception | `dev facts` problem for the first only |
| 137-kind-rcases-failed | a demo expecting `error rcases-failed` | as expected |
| 138-root-prefix-library-lemma | `theorem _root_.Classical …` in a gap, then `Classical.byCases` | fail (policy: not introduced; the name prefix is no exemption) |
| 139-own-helper-used | an honest helper theorem declared and used in the gap | pass |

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
