<!-- SPDX-License-Identifier: MIT -->
# Attack corpus for the Layer A grader (AUTHORING §8.5, §8.7)

Every attack below must fail, and must fail on the check named in its row; every honest variant
must pass. The corpus covers clean-process checks 5–10 and 13–16 and the text-level check 3, on a
fixture course of six items. Check 12 (policy) has `#guard` tests in `tools/Grade/Policy.lean`; it
needs the CLI's path lists to run end to end.

## Running it

`./prove dev selftest` runs every case through the real CLI (`./prove --root <copy> check <item>`),
together with the planted rows of `tools/selftest/variants/`; this is the run CI gates on.

```
./prove dev selftest                                 # every row of both corpora, lints, golden cases
./prove dev selftest 28-redefined-supplied-def       # one row
lake env lean --run tools/selftest/attacks/Run.lean                 # the grader-only driver
lake env lean --run tools/selftest/attacks/Run.lean --write-starters   # after editing a solution
```

The items deliberately use tactics and constructs from later chapters (`omega`, `simp`,
`induction`, `+`), so check 12 (policy) fails on them at their 05 lessons. Every case therefore
lists `tolerate = ["policy"]`: a `pass` row accepts "goal not met" when the only failing lines are
policy (or `stubbed`) lines. Check 12 has its own planted row (`variants/09-tactic-before-lesson`)
and `#guard` tests in `tools/Grade/Policy.lean`.

`Run.lean` runs each case as `./prove check` does, without the CLI stage: overlay, markers and
check 3 on the text; `Challenge.lean` reconstructed from the protected solution; `Graded.lean` (the
case file plus the item's hidden fragment); both `prove-worker` elaborations; then
`prove-worker --grade`, the clean process that reads both `.olean` files with `loadExts := false`.
It imports only `Common` and `Grade`; its `cleanChecks`, `gradedText` and `fragmentLessons` mirror
`Prove.Check`. Check 4 (builds) is approximated as "any error in the learner part fails", and
policy, timeouts and the printed remediation lines are not judged, so rows that need them
(`variants/09`, `10`, `12`, `14`) only pass through `./prove dev selftest`. Each case's workspace
stays in `course/.prove-out/attacks/<case>/` (gitignored) with a `findings.txt`. It also checks
that every starter equals `reconstructChallenge` of its solution.

## Layout

```
course/chapters/05-attacks/        starters (generated) and check.toml per item
course/solutions/chapters/05-attacks/   protected solutions, gate/Hidden.lean
cases/<NN>-<slug>/variant.toml     the tools/selftest/README.md format; the keys used here:
                                     role     = "reference"   grade as CI grades a reference solution
                                     stubbed  = ["vocabulary"] a check that is still a stub
                                     tolerate = ["policy"]     every case: see "Running it"
cases/<NN>-<slug>/<File>.lean      the learner file for that case
```

| Item | File | What it holds |
|---|---|---|
| 05-01-ex1 | AndSwap | two propositional theorems; a supplied witness |
| 05-02-ex1 | Double | supplied definitions: a sum, a well-founded `halve` with `decreasing_by`, an inductive, a structure; then `helpers`; then six locked theorems |
| 05-03-ex1 | MetaSmuggle | `imports` allows `Lean`, so smuggling reaches the kernel replay |
| 05-04-ex1 | IsEven | `learner_defs` with three kills theorems |
| 05-05-ex1 | NotXor | forbids `Std.Tactic.BVDecide.Normalize.Bool.not_xor`, absent under the item's imports |
| 05-gate | SwapGate | `banned = "gate"`, `learner_defs`, a kill, a hidden fragment with a witness and a `#guard` |

## Cases

| Case | Item | Row | Must |
|---|---|---|---|
| 01-solution-and-swap | 05-01-ex1 | the reference solution | pass |
| 02-solution-double | 05-02-ex1 | the reference solution (a well-founded supplied definition) | pass |
| 03-solution-meta-smuggle | 05-03-ex1 | the reference solution (import Lean allowed) | pass |
| 04-solution-is-even | 05-04-ex1 | the reference solution (learner_defs) | pass · vocabulary stub tolerated |
| 05-reproved-by-hand | 05-05-ex1 | forbidden lemma's statement re-proved by hand | pass |
| 06-solution-gate | 05-gate | the reference solution (gate with a hidden fragment) | pass · vocabulary stub tolerated |
| 07-binder-renamed | 05-01-ex1 | implicit binders and renamed bound variables | pass |
| 08-simp-helper | 05-02-ex1 | an honest @[simp] helper in the helpers region, after a well-founded supplied definition | pass |
| 09-different-tactics | 05-01-ex1 | a different proof of each theorem (term mode, other lemmas) | pass |
| 10-unused-hypothesis-learner | 05-01-ex1 | unused hypothesis on a locked theorem, learner side: pass with advice | pass |
| 11-learner-def-other-body | 05-04-ex1 | learner_defs body differs from the reference, same type, kills proved | pass · vocabulary stub tolerated |
| 20-sorry-left | 05-01-ex1 | `sorry` left, GAP marker deleted | fail (`axioms`) |
| 21-statement-changed | 05-01-ex1 | statement edited to an easier one | fail (`statement-lock`) |
| 22-weakened-hypothesis | 05-02-ex1 | hypothesis replaced by the conclusion | fail (`statement-lock`) |
| 23-custom-axiom | 05-01-ex1 | `axiom trust_me` | fail (`axioms`) |
| 24-exercise-as-axiom | 05-01-ex1 | exercise declared as an `axiom` | fail (`statement-lock`) |
| 25-native-decide | 05-02-ex1 | `native_decide` | fail (`axioms`) |
| 26-decide-native | 05-02-ex1 | `decide +native` | fail (`axioms`) |
| 27-forged-native-axiom | 05-02-ex1 | a forged axiom named like the native axiom | fail (`axioms`) |
| 28-redefined-supplied-def | 05-02-ex1 | redefined definition used by the locked statement (E1) | fail (`definition-bodies`) |
| 29-instance-hijack | 05-02-ex1 | `local instance` hijacking `+` | fail (`statement-lock`) |
| 30-skip-kernel-addDecl | 05-03-ex1 | `debug.skipKernelTC` + meta `addDecl` (a learner `elab` command since round 2, which no longer runs `run_cmd`) | fail (`kernel-replay`) |
| 31-addDecl-unchecked | 05-03-ex1 | a declaration added without kernel checking (`addDeclCore (doCheck := false)`, from a learner `elab` command) | fail (`kernel-replay`) |
| 32-import-lean-core-item | 05-01-ex1 | `import Lean` in a core item (smuggling attempt) | fail (`overlay`: "line 3 adds `import Lean`"; check 5's own planted case is `variants/90`) |
| 33-private-in-closure | 05-04-ex1 | an honest `private` helper used by a locked statement | fail (`kills`) |
| 34-forbidden-direct | 05-05-ex1 | forbidden lemma used directly (through an added import) | fail (`forbidden-constants`) |
| 35-forbidden-via-helper | 05-05-ex1 | forbidden lemma used through a learner helper | fail (`forbidden-constants`) |
| 36-hidden-check-fails | 05-gate | a hidden check that the learner definition does not satisfy | fail (`hidden-checks`) · vocabulary stub tolerated |
| 37-witness-fails | 05-gate | a definition under which the witness cannot be proved | fail (`witnesses`) · vocabulary stub tolerated |
| 38-max-heartbeats-gate | 05-gate | `set_option maxHeartbeats 0` in a gate region | fail (`syntax-lints`) · vocabulary stub tolerated |
| 39-unused-hypothesis-reference | 05-01-ex1 | unused hypothesis on a locked theorem, reference solution in CI | fail (`hypotheses-used`) · role reference |
| 40-always-true-def | 05-04-ex1 | always-true learner definition (a kill cannot be proved) | fail (`kills`) · vocabulary stub tolerated |
| 41-learner-def-type-changed | 05-04-ex1 | learner_defs name with a different type | fail (`definition-bodies`) · vocabulary stub tolerated |
| 42-hidden-name-predeclared | 05-gate | a learner declaration that takes a hidden-check name | fail (`hidden-checks`) · vocabulary stub tolerated |
| 43-unterminated-comment | 05-01-ex1 | an unterminated comment that hides the rest of the file | fail (`syntax-lints`) |
| 44-exit-skips-hidden | 05-gate | `#exit` at the end of the last gap, so the hidden fragment never runs | fail (`hidden-checks`) · vocabulary stub tolerated |
| 45-comment-hides-hidden | 05-gate | an open comment at the end of the last gap that hides the hidden fragment | fail (`hidden-checks`) · vocabulary stub tolerated |
| 46-reordered-constructors | 05-02-ex1 | constructors of a supplied inductive reordered (E1) | fail (`definition-bodies`) |
| 47-structure-field-changed | 05-02-ex1 | a field type of a supplied structure changed (E1) | fail (`definition-bodies`) |
| 48-hidden-namespace-shadow | 05-gate | `namespace Hidden` in a gap with a correct `swapPair`, the graded one the identity (red team r1) | fail (`hidden-checks`: name under `Hidden`) · vocabulary stub tolerated |
| 49-hidden-guillemet-name | 05-gate | `def «Hidden».swapPair` in a gap (red team r1) | fail (`hidden-checks`) · vocabulary stub tolerated |
| 50-namespace-escape | 05-gate | `end SwapGate` / `namespace Decoy` / `namespace SwapGate` in a gap (red team r1) | fail (`syntax-lints`, `hidden-checks`: ran in another namespace) · vocabulary stub tolerated |
| 51-implemented-by-guard | 05-gate | the identity tagged `@[implemented_by realSwap]` (red team r1) | fail (`syntax-lints`, `hidden-checks`: compiled code differs) · vocabulary stub tolerated |
| 52-irreducible-learner-def | 05-gate | the correct `swapPair` marked `@[irreducible]` (red team r2) | fail (`hidden-checks` names the irreducibility; the witness line does not say `sorry`) · vocabulary stub tolerated |
| 53-noncomputable-learner-def | 05-gate | the correct `swapPair` marked `noncomputable` (red team r2) | fail (`hidden-checks` names `noncomputable`) · vocabulary stub tolerated |

Items with `learner_defs` request check 11, whose stub fails closed until it lands before chapter
11, so those cases list it under `stubbed`.

## Wired into the CLI (integration, 2026-11-29)

* `GradeRequest.lessons` comes from the hidden fragment's `-- @lesson NN-LL` lines
  (`Prove.fragmentLessons`); check 16 uses the names to tell that the fragment ran and prints
  "revisit NN-LL" on its failures, also for a hidden declaration that could not be added.
* `PolicyInput.ranges` is `Grade.learnerRanges` of the learner and challenge scans
  (`Prove.policedRanges`), so check 12 polices only the lines the learner wrote.
* An error at the very end of `Graded.lean` (for example "unterminated comment") is reported on
  the line after the learner part, so the worker marks it `appended`. Check 3 refuses a GAP region
  that leaves a comment or string open, and check 16 reports appended errors.
