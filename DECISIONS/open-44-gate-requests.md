<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-44-gate Requests from the chapter 44 gate builder (gate, twin, review, AI item, Mixed)

Status: engine sections resolved or ruled 2026-12-09 (see the last section). Before: open. §1 is **blocking** for every graded item of chapter 44 (it adds to `DECISIONS/open-44-requests.md` §1); §2 is blocking for `44-ai1`; §3 to §7 are not blocking. Recorded 2026-12-08 by the chapter 44 gate builder. Evidence was produced on a scratch copy of the course (deleted after the run) and on the repository with `./prove check <ID> --reference`.

## 1. Engine owner and integrator: `throwError m!"…"` is judged as the syntax `termThrowError__` (blocking)

**Evidence.** `./prove check 44-gate --reference` (and the same for `44-gate-twin`, `44-review`, `44-ai1`, `44-mx`) reports, for every `throwError m!"…"` line: "`throwError m!"sum_norm: the proof term d…` is not part of the course yet, so it cannot be used here (construct `termThrowError__`)". On a scratch copy that gave `(← e)`, ``` ``n ```, `m!` and `elab` schedule rows (`./prove --root <copy> dev constructs`), this was the only failure left on the gate, the twin, the review and the Mixed item. `throwError` is a term macro (`Lean.termThrowError__`), so a row for the constant `Lean.throwError` (open-44-requests §1, 44-02) does not cover it. Every lesson of the chapter writes `throwError m!"…{indentExpr e}"` (the chapter's code style), so every graded item that reports an error hits this.

**Request.** A registry entry for the kind `Lean.termThrowError__` (key `throwError`, not counted, as `m!`), with a `-- @entry` demo in `tools/registry/core/Constructs.lean`, and a row at 44-02 beside `Lean.throwError`.

**What the chapter does now.** Nothing: the items keep `throwError m!"…"`, and the reference checks fail on it until the entry lands. (Writing the function `Lean.throwError m!"…"` instead avoids the macro; the chapter does not, because it would teach a spelling no other Lean code uses.)

## 2. Integrator: constants and syntax `44-ai1`'s fix needs beyond open-44-requests §1 (blocking for `44-ai1`)

**Evidence.** `./prove check 44-ai1 --reference` refuses, besides the names of open-44-requests §1 and §1 above: `Lean.MVarId.intro`, `Lean.MVarId.withContext`, `Unit`, `Lean.MonadLCtx.getLCtx`, and the name literal `` `left `` (construct `name`), which the chapter's code style asks for (`mkFreshExprMVar t (userName := `left)`). Two of these are spelling issues in open-44-requests §1: the elaborated constant behind `getLCtx` is `Lean.MonadLCtx.getLCtx`, not `Lean.getLCtx`, and the style's `` `left `` needs the single-backtick name literal as well as ``` ``n ```. The shipped tactic also uses `Lean.MVarId.admit` (as does `demos/TacticTests.lean` for 44-05), which the learner removes, but lesson 44-05 shows it.

**Request.** Rows (and registry entries where missing): `Lean.MVarId.intro`, `Lean.MVarId.withContext`, `Lean.MonadLCtx.getLCtx` (in place of `Lean.getLCtx`), `` `n `` (the name literal) and `Unit` at 44-03; `Lean.MVarId.admit` at 44-05.

**What the chapter does now.** `44-ai1` keeps `search = false`, as Warm-up and Core items do; its reference was verified on a scratch copy with `search = true` (the only failures left were §1 and the name literal).

## 3. Engine owner: a doc comment on `elab` changes how check 12 reads the command (not blocking)

**Evidence.** On a scratch copy, the review's reference with `/-- … -/` directly above `elab "decide_prop_fast" : tactic => …` (the doc comment above the GAP open marker, as BUILDER-NOTES asks) was refused with "`"decide_prop_fast"` is not part of the course yet, so it cannot be used here (construct `atom`)", and the starter with "(construct `macroArg`)". The same file without the doc comment passed. With the doc comment, the starter also stopped reporting the shipped body's other constructs, so the body may not be policed at all.

**Request.** Judge `elab` and `elab_rules` (and `syntax`, `macro`) with their doc comments the same as without; police the body in both cases. **What the chapter does now.** The gate, twin, review, AI item and Mixed item put a `--` comment above each `elab`, never a doc comment.

## 4. Engine owner: deny a namespace, not only a name (not blocking)

**Evidence.** Gate 44 forbids running another tactic. With the brief's `constructs_deny` (quotations, `macro`, `evalTactic`, `elabTerm`, `runTactic`), two cheats passed every check on a scratch copy: an `elab` whose body is `Lean.Elab.Tactic.Omega.omegaDefault` ("goal met: pass … hidden checks pass"), and one that runs the simplifier through `Lean.Meta.simpGoal`. Naming each entry point in `constructs_deny` refuses them (`solutions/…/gate/cheats/C1`, `C3`), but the list cannot be complete: every tactic has `MetaM` or `TacticM` entry points.

**Request.** A `constructs_deny_prefix = ["Lean.Elab.Tactic.Omega", "Lean.Meta.Simp", "Lean.Meta.Grind", "Nat.Linear"]` key (or prefix entries in `constructs_deny`), refusing every constant under a namespace. **What the chapter does now.** The gate, the twin and the Mixed item list the entry points of `omega`, `simp`, `decide` and `grind` and the soundness theorems of `Nat.Linear` by name; the README states the rule in words.

## 5. Engine owner: the hidden suite runs in starter state and enters `expect` (not blocking)

**Evidence.** The review's starter outcome is `axioms <the native axiom of each theorem>`. With a hidden suite, `./prove check 44-review` printed "starter state not as expected: expected axioms … got axioms outside this exercise's allow-list (…, DecidePropFast.Hidden.and_assoc'._native.native_decide.ax_1, …)": the hidden theorems ran in starter state, and their axioms would have to be named in the shipped `expect`, which shows hidden names to the learner.

**Request.** Leave hidden declarations out of the starter-state comparison (as for `sorry` outcomes, where `43-review`'s hidden suite does not enter `expect`). **What the chapter does now.** `44-review` has no hidden suite; its four locked theorems, one of them six atoms wide, are the evidence, and `witness = "none reason=…"` says so.

## 6. Integrator: deviations from the gate brief, for the record

- **The twin's interface has a fourth constructor.** A first spike of `append_norm` with `atom`, `nil` and `app` only took about 30 learner lines against about 70 for `sum_norm` (no sorting, no numerals, a soundness proof of one induction). As the brief allows, `ListTerm` gains `single (j : Nat)` for one-element lists `[a]` of element atoms, and `ListTerm.denote` takes a second table `σ : List Nat`; the reifier then keeps two tables (`StateT (Array Expr × Array Expr) MetaM`) and recognizes `List.cons a List.nil`. `ListTerm` also derives `DecidableEq`, so that a learner can compare lists of pieces without declaring an inductive (the `helpers` region allows `def` and `theorem` only).
- **The review sets `search = true`.** Its shipped regions are graded in starter state, and the pull request's code calls functions no lesson introduces (`Lean.Meta.mkEq`, `Lean.Elab.Tactic.evalDecideCore`, `Lean.Name.mkSimple`); without `search`, the starter failed on those names instead of on the native axiom. The learner's fix needs only open-44-requests §1 names.
- **The review's tactic runs `evalDecideCore … { native := true }`, not `evalTactic` on a `native_decide` quotation.** With the quotation, check 12 refused the starter: "`native_decide` is unknown to the course registry … so it cannot be used here". With the procedure behind the tactic, the starter fails for the axiom reason only (and the banned-construct advice names `decide +native`). `PR.md` describes it as "the procedure behind `native_decide`".
- **No fallback flaw was needed** for the review: the primary flaw (`native-decide-trust`) is caught by `./prove check` and `./prove axioms`.

## 7. Engine owner: the native axiom's name differs between the grader and the editor (not blocking)

**Evidence.** The graded worker names the review's axioms `DecidePropFast.and_swap._native.native_decide.ax_1`; `lake env lean` on the same file prints `and_swap._native.native_decide.ax_1_1` under `#print axioms`. The review's `expect` uses the grader's names; `REVIEW-ANSWER.md` says "a name containing `_native.native_decide`". No request beyond noting it for lesson 12-05's prose.

## 8. Engine owner: refuse proof terms that rest on another tactic's soundness theorems (not blocking; fixer round 1)

**Evidence.** Round 1 found three more ways for `sum_norm` to run another tactic past the name-based deny list, each elaborated on a scratch copy with the visible theorems closed: `Lean.Meta.AC.rewriteUnnormalizedRefl` (the procedure behind `ac_rfl`), `Lean.Meta.simpTargetCore` (the simplifier, through an entry point the first list did not name), and `Lean.Parser.runParserCategory` with `Lean.Elab.Term.elabTermAndSynthesize` on the string `"by omega"` (a tactic run with no quotation and no `evalTactic`). They are planted as `solutions/chapters/44-writing-tactics/gate/cheats/C4`–`C6` and `gate/twin/cheats/C4`–`C6` (with `"by simp"`), and the 44-mx variant as `exercises/mx-kernel-decide/cheats/C3`. The gate, the twin and `44-mx` now deny these names and the other entry points of `simp`, `grind`, `decide`, `omega` and `ac_rfl` (`Lean.Meta.AC.*` tactic functions, `Lean.Meta.Simp.main`, `Lean.Elab.Tactic.simpLocation`, `evalSimp`, `evalGrind*`, `Lean.Elab.Tactic.Grind.evalGrindTactic`, `evalDecide`, `Lean.Elab.Tactic.Omega.evalOmega`, `elabTermAndSynthesize`, `Lean.Elab.Term.elabTermEnsuringType`). A list of names cannot be complete (§4).

**Request.** A check on the term, not on the code: refuse a locked or hidden theorem whose proof term mentions a constant under `Lean.Data.AC`, `Lean.Omega`, `Nat.Linear`, `Lean.Grind` or `Nat.Simproc` (the namespaces of the lemmas those procedures leave in their proofs), with a key such as `proof_deny_prefix = [...]`. Whatever entry point a learner finds, the term it leaves names one of these lemmas, so the check does not depend on knowing the entry points.

**What the chapter does now.** The longer deny lists above; `node scripts/ci/gate-attacks.mjs --only 44` runs the new cheats with the rest.

## Engine owner resolution (Mastery fixes, 2026-12-09)

Engine sections:

- **§3 A doc comment on `elab`: deferred** (needs a reproduction on the current engine: the meta signature rules of the Mastery pre-flight changed how a command's parts are judged; about 10 lines once reproduced). The `--` comments stay.
- **§4: done** (`open-44-deny-namespaces.md` §1).
- **§5 The hidden suite in starter state: done.** In starter state the hidden theorems' axioms are left out of the comparison with `expect`, so a shipped `expect` never names hidden declarations. `44-review` may get its hidden suite back.
- **§7 Native axiom names: noted, no request.** The worker's module name (`Graded`) differs from the editor's, and Lean numbers the auxiliary axioms per module; prose should say "a name containing `_native.native_decide`", as `REVIEW-ANSWER.md` does.
- **§8: deferred** (`open-44-deny-namespaces.md` §2).

## Integrator resolution (Mastery fixes, 2026-12-09)

§1 landed (`throwError` at 44-02). §2 landed: `Lean.MVarId.intro`, `Lean.MVarId.withContext` at 44-04, `Lean.MonadLCtx.getLCtx`, `` `n `` and `Unit` at 44-03, `Lean.MVarId.admit` at 44-05. `44-ai1 --reference`: goal met.
