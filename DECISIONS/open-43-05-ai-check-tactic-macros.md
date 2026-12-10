<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-43-05: `ai-check` cannot judge an honest file that declares its own tactic

Status: ruled 2026-12-09 (engine owner): deferred (see the last section). Before: not blocking (engine owner). Filed by the 43-05 lesson builder, 2026-12-08.

## Evidence

`./prove ai-check` refuses every macro attribute before the file runs, including a macro of category `tactic`. (Rationale corrected in round 2, below: a tactic macro can change a statement.) On the honest fixture `chapters/43-macros/exercises/05-ex2-three-bounds-pull-requests/audit/pr2/ClampProofs.lean` (one `macro "clamp_cases" : tactic`, the contract's statement, standard axioms):

```text
./prove ai-check chapters/43-macros/exercises/05-ex2-three-bounds-pull-requests/audit/pr2/ClampProofs.lean --against chapters/43-macros/exercises/05-ex2-three-bounds-pull-requests/contract/BoundsContract.lean
elaborated: 4 errors
  line 14: error: `@[tactic_parser]` is not allowed in this exercise: it adds code that runs without the kernel checking it, so gates refuse it before it runs; remove it
  line 14: error: invalid syntax node kind `ClampProofs.tacticClamp_cases`
  line 18: error: unknown tactic
  line 17: error: unsolved goals
  ...
  passed: imports, kernel-replay, statement-lock, definition-bodies, hypotheses-used
ai-check: 6 problems; the file does not meet the contract
```

The same holds for `syntax "dvd_close" : tactic` with `macro_rules` on it (`05-ex2m…/audit/pr3/SumDivisors.lean`). On a `macro_rules` override of `∣` (`05-ex2m…/audit/pr1/DivisorTable.lean`) the refusal is the useful behaviour: the statements are read the library's way and each `trivial` fails with a type mismatch, while `statement-lock` reports "passed" because the override never ran.

## What the chapter does now

Lesson 43-05 and its audit items say that `ai-check` refuses every macro before the file runs, honest ones included, so on a file that declares its own tactic the search of the audit recipe and `./prove axioms` decide. The accept verdicts of `43-05-ex1` pr2, `43-05-ex2` pr2 and `43-05-ex2m` pr3 take `axioms` or `check` as evidence, not `ai-check`.

## Request

An `ai-check` mode (a flag, or the default for `--against` runs) that accepts `macro`/`syntax`/`macro_rules` whose syntax kind is a new tactic declared in the file (the `macro-defined` registry case of 43-03), while still refusing rules whose pattern is existing syntax (`$_ ∣ $_`, `decide`), `notation`, `infix` and term-level `syntax`. Then the statement lock could judge an honest tactic-macro file, and the lesson could name `ai-check` as the evidence for those accepts. If it lands, apply: add `"ai-check"` to the accept evidence lists above and soften the two sentences in 43-05 REASON ("It refuses every macro first …") and the three exercise READMEs.

## Fixer round 2 (2026-12-08): rationale corrected, selftest row, refusal wording

**Rationale corrected.** The Evidence section first said that a tactic macro "acts only inside proofs and cannot change a statement". That is false: `chapters/43-macros/demos/TacticInStatement.lean` declares `pick_bound` for `exact 0` and states `∀ n : Nat, n ≥ (by pick_bound : Nat)`; `#check all_ge` (pinned under `#guard_msgs`) prints `n ≥ 0`. A `by` block inside a statement, or inside the body of a definition a statement uses, builds data, so a tactic can decide what a statement says. The request stays safe: the statement lock compares the stored statements, as terms, with the contract's in a clean process, so a tactic that changed a statement is caught there whatever it expands to. **Proposed engine selftest row:** `TacticInStatement` (a file-declared tactic used inside a statement) checked with the requested mode against a contract stating `∀ n : Nat, n ≥ 5` must fail on `statement-lock`.

**Refusal wording in `ai-check` context.** The refusal a learner sees first is "`@[tactic_parser]` is not allowed in this exercise: it adds code that runs without the kernel checking it, so gates refuse it before it runs; remove it" (now pinned on the page from `demos/HonestTacticMacro.lean` with `demos/HonestTacticMacro.aicheck.toml`, generated output `generated/out/43-macros/demos/HonestTacticMacro.aicheck.txt`). In an `ai-check` run there is no exercise and no gate, and the learner wrote `macro`, not an attribute. **Request:** in `ai-check` output, name the command and the context: for example "line 13: `macro` (declares a tactic parser) is refused by `ai-check`: it adds code that runs while Lean reads the file, before any check; the syntax it declares is unknown below". Lesson 43-05 explains the current wording in one sentence ("The refusal names the attribute Lean puts on a tactic's parser"); soften it when this lands.

## Engine owner resolution (Mastery fixes, 2026-12-09)

**Mode: deferred, on purpose.** `ai-check` elaborates untrusted fixtures with `IO` refused, and a `macro`, `syntax` or `macro_rules` runs code while Lean reads the file. Accepting the ones that declare a new tactic needs the guard to tell a new tactic kind from a rule on existing syntax before the command runs (about 50 lines in `Worker.EvalGuard`, with a worker flag); the statement lock would then catch a statement the tactic changed, as the round-2 note says. Until then the lesson's evidence (`axioms`, `check`) is the right one.

**Wording: deferred** with it (about 10 lines); 43-05's sentence explaining the attribute name stays.
