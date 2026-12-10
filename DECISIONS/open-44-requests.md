<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-44 Requests from chapter 44 (writing tactics)

Status: engine sections resolved or ruled 2026-12-09 (see the last section). Before: open. §1, §2 and §2b are **blocking** for the graded items of chapter 44 (check 12 refuses every Lean API name and the commands `elab`, `elab_rules`, `simproc`, `grind_pattern` until rows and registry entries exist); the chapter builds the items and records the policy failures in `AUDIT-LOG/44.md` until they land. §3 to §5 are not blocking. §6 to §10 record decisions the chapter applied and ask the integrator to confirm. Recorded 2026-12-08 by the chapter 44 lead.

## 1. Integrator and engine owner: construct rows and registry entries (blocking)

**Evidence.** Policy spikes on a scratch copy (`.prove-out/scratch/44-lead/course`, deleted after the run), a `meta = "same-file"` item at 44-03 with `imports = ["Init", "Lean"]`:

- With `elab` given a row in the copy's schedule and `search = true`, a reference whose `elab` calls `evalTactic (← `(tactic| omega))` passed every check except `policy: \`omega\` is not allowed in this exercise (line 13, Spike._aux_Graded___elabRules_Spike_tacticClose_sum_1)` under `tactics_deny = ["omega"]`: check 12 sees tactics inside a tactic quotation. `constructs_deny = ["quot-tactic"]` and `constructs_deny = ["Lean.Elab.Tactic.evalTactic"]` refused the same reference by name. Gate 44 relies on both (brief in the chapter plan).
- Without `search = true`, every Lean API name is refused, and `./prove --root <copy> dev constructs` says "is scheduled at 44-03 on a path but has no entry in tools/registry/constructs.core.json" for each name, so each needs a registry entry with a `#check` demo as well as a row.
- A reference at 44-02 that builds a term with `mkAppM ``And.intro #[hq, hp]` and `xs[2]!` was refused: "`#[…]` is introduced in 09-06, a lesson that not every path through lesson 44-03 takes" (the math-express variant of `mastery-math`). §6 covers this.

**Rows to add** (package `core`; `chapter.json` lists the same items in each lesson's `constructs`, so `split-check` reports "constructs disagree" for 44-01 to 44-05 until promotion). Syntax tokens are registered already and wait for these rows (`./prove dev constructs`: "registered, waiting for a schedule row"); library constants need a registry entry each.

| Lesson | Syntax (registered) | Library constants (registry entry and `#check` card needed) |
|---|---|---|
| 44-01 | `(← e)`, ``` ``n ```, `m!` | `Lean.Expr`, `Lean.Expr.bvar`, `Lean.Expr.fvar`, `Lean.Expr.sort`, `Lean.Expr.const`, `Lean.Expr.app`, `Lean.Expr.lam`, `Lean.Expr.forallE`, `Lean.Expr.isAppOfArity`, `Lean.Name`, `Lean.mkConst`, `Lean.mkApp2`, `Lean.Meta.MetaM`, `Lean.Core.CoreM`, `Lean.Elab.Term.TermElabM`, `Lean.Elab.Tactic.TacticM`, `Lean.getConstInfo`, `Lean.ConstantInfo.type`, `Lean.ConstantInfo.value!`, `Lean.logInfo` |
| 44-02 | `elab` (term form first, §7) | `And.left`, `And.right`, `True.intro` (a name quotation such as ``` ``And.left ``` counts as a use: check 12 refused it on the copy), `Lean.Meta.whnf`, `Lean.Meta.inferType`, `Lean.Meta.isDefEq`, `Lean.Meta.mkAppM`, `Lean.Elab.Term.elabTerm`, `Lean.throwError`, `Lean.indentExpr`, `Lean.Syntax`, `Lean.mkNatLit`, `Lean.mkApp`, `Lean.Expr.getArg!` |
| 44-03 | `elab_rules` | `Lean.MVarId`, `Lean.Elab.Tactic.getMainGoal`, `Lean.MVarId.getType`, `Lean.MVarId.assign`, `Lean.Elab.Tactic.replaceMainGoal`, `Lean.Elab.Tactic.withMainContext`, `Lean.Meta.mkFreshExprMVar`, `Lean.Expr.mvarId!`, `Lean.getLCtx`, `Lean.LocalContext.findDeclM?`, `Lean.LocalDecl.type`, `Lean.LocalDecl.toExpr`, `Lean.mkArrow`, `Lean.LocalDecl.isImplementationDetail` (fixer round 1: every context search skips hidden declarations) |
| 44-04 | none | `Lean.ToExpr`, `Lean.toExpr`, `Lean.Meta.mkEqRefl`, `Lean.Meta.mkListLit`, `Lean.Expr.hasLooseBVars`, `Array.findIdxM?`, `StateT.run`, `Lean.Level.zero`, `Lean.mkApp3`, `List.getD`, `Lean.Meta.check` (fixer round 2: `decide_prop` checks its term before it assigns), `Lean.MVarId.intro`, `Lean.MVarId.withContext` (fixer round 2: moved here from 44-03; 44-04 teaches them in its deeper fold "Opening binders inside a tactic", and the Stretch `44-04-ex3` uses them; also `open-44-gate-requests.md` §2) |
| 44-05 | `simproc`, `grind_pattern` (§2) | `Lean.Meta.Simp.Step`, `Lean.Meta.Simp.Step.done`, `Lean.Meta.Simp.Step.continue`, `Lean.Expr.appArg!`, `Lean.Expr.nat?` |

The term quotation `` `(…) `` and `syntax` are expected from chapter 43 (§9). The signature parts of `elab` (`h:term:max`, `: tactic`, `: term`) are judged with the command (`Grade.metaHolderKinds`).

**What the chapter does now.** Warm-up and Core items use only the constants above. Gate 44, its twin, the Stretch and the Mixed item set `search = true` (finding API is part of writing a tactic from a blank page) together with `constructs_deny` (§1 evidence). Lessons show a `#check` card for each constant they introduce, pinned in a demo.

### 1a. Fixer round 1 (2026-12-08): every syntax kind still refused, named

**Evidence.** `./prove check 44-01-ex1 --reference` on the repository still prints four check-12 lines (`Lean.Expr.const`, `.app`, `.forallE`, `.lam`, "not introduced in the course yet"); `44-04-ex2` and `44-gate` add the syntax kinds below. With the library-constant rows of the table above simulated by `search = true` on a scratch copy, these syntax kinds are what remain; each needs a registry entry (engine) and a schedule row (integrator):

| Kind check 12 reports | Spelling in the chapter | Row |
|---|---|---|
| `termThrowError__` | `throwError m!"…{indentExpr e}"` (with `m!`, already registered) | 44-02, beside `Lean.throwError` |
| `quotedName` (its atom reported as `name` in a named argument) | `` `left ``, `` `mp ``, `` `h `` | 44-03 |
| `doubleQuotedName` | ``` ``And ```, ``` ``sound ``` | 44-01 (registered; waits for its row) |
| `nestedAction` | `(← e)` and `if ← c then` | 44-01 (registered; waits for its row) |
| `«command__Simproc__[_]_(_):=_»` | `simproc reduceDouble (double _) := …` | 44-05 (§2) |
| `grindPattern` | `grind_pattern size_le => size (x :: xs)` | 44-05 (§2) |
| learner term syntax (`«termSwap%_»` and the like) | `pair% a b`, `mp% h a`, `dvd_mul% a b` | 44-02 (§2b) |

The chapter does not rewrite its solutions to `Lean.throwError m!"…"` or `Lean.Name.mkSimple "…"` to pass today: those spellings are not what Lean code is written with, and the chapter's code style asks for `throwError` and name literals. Until these land, 20 of the 26 references fail check 12 and the chapter does not meet AUTHORING §16.2; `AUDIT-LOG/44.md` (fixer round 1) records the verdict lines. When they land, rerun `./prove check <ID> --reference` on all 26 items and `node scripts/ci/referenced-items.mjs --core --chapters 44`, and record the verdict lines there.

### 1b. Fixer round 2 (2026-12-09): `List.filter` and `List.head?` are on the software branch only

**Evidence.** Round 2 review ran `./prove check 44-04-ex2 --reference` on the round 1 layout, whose reference falsifier was `((assignments n).filter fun v => !f.evalB v).head?`, and got "`List.filter` … is not available yet at lesson 44-04" and the same for `List.head?`. `generated/schedule.constructs.json` has their rows at 25-05 and 25-04, on the software branch; the `mastery-math` path never takes those lessons, and `search = true` does not lift a name that has a row on another path.

**What the chapter does now.** The falsifier moved to the Stretch `44-04-ex3`, whose reference folds over the rows with `List.foldr` (no row, so `search = true` admits it) and `if`; its `vocabulary` lists the names the body uses (`Formula`, `Formula.evalB`, `assignments`, `Bool`, `Option`, `Option.some`, `Option.none`, `List`, `List.foldr`, `ite`). With the §11 rows simulated, `./prove --root <copy> check 44-04-ex3 --reference` prints "goal met: pass". **Request (integrator).** Either give `List.filter` and `List.head?` an `also_introduced_in` row on `mastery-math` before chapter 40, or confirm that Mastery items must avoid them.

## 2. Engine owner: `simproc` and `grind_pattern` (blocking for 44-05 items)

**Evidence.** The same scratch item with a learner `simproc reduceDouble (double _) := fun e => …` and `grind_pattern size_le => size (x :: xs)` elaborated with no errors in the graded worker, and check 12 refused both: "`simproc reduceDouble (double _) := fun e…` is not part of the course yet, so it cannot be used here (construct `«command__Simproc__[_]_(_):=_»`)" and "`grind_pattern size_le => size (x :: xs)` is not part of the course yet (construct `grindPattern`)". Committed demos: `chapters/44-writing-tactics/demos/Simprocs.lean`, `LyingSimproc.lean`, `GrindPattern.lean`.

**Request.** (a) Registry entries `simproc` (kind `«command__Simproc__[_]_(_):=_»`) and `grind_pattern` (kind `grindPattern`), counted, rows at 44-05 (§1). (b) Add both commands to `Gap.metaStarts`, so a GAP whose solution starts with one ships the placeholder `-- GAP` (a `sorry` cannot stand in for a command). (c) Note that `grind_pattern` takes no doc comment (`demos/GrindPattern.lean` uses a line comment; a `/-- … -/` before it is a parse error).

## 2b. Engine owner: learner-declared term syntax (blocking for 44-02 items, with a fallback)

**Evidence.** On the scratch copy, a 44-03 reference whose learner region declares `elab "swap% " h:term:max : term => …` and whose locked theorem is proved by `exact swap% h` got `policy: \`swap% h\` is not part of the course yet, so it cannot be used here (construct \`«termSwap%_»\`)`. A learner tactic declared the same way (`elab "close_true" : tactic => …`, used as `close_true`) passed as the registry entry `macro-defined`: only tactics a file declares are covered.

**Request.** Treat term syntax that the learner's own file declares (`elab … : term`, `macro … : term`, `syntax … : term` with `elab_rules`/`macro_rules`, and `notation`/`infix`, which chapter 43-02 meets too) as file syntax (`@file-syntax`), introduced at 43-02 for notation and at 44-02 for term elaborators, as `macro-defined` does for tactics at 43-03.

**What the chapter does now.** 44-02's items are written with the use in a g-region, as for tactics. If the request is refused, the fallback is to put the theorems that use the elaborator outside the GAPs (course text is not policed), with `expect = "parse-error"` in the starter (the syntax does not exist until the learner's `elab` declares it) and the hidden suite unchanged.

## 3. Engine owner: message kinds (not blocking)

**Evidence.** `generated/facts/44.json` gives `first_error_kind: ""` for:

| Demo | Message |
|---|---|
| `demos/AssignUnchecked`, `demos/LyingSimproc` | `(kernel) declaration type mismatch, '…' has type … but it is expected to have type …` |
| `demos/EvalTacticM` | ``Unable to synthesize `MonadEval` instance to adapt`` |
| `demos/SorryInElab` | ``Tactic `….tacticNot_yet` has not been implemented`` |
| `demos/ForgotContext` | a tactic author's own `throwError` text (stays unclassified) |

**Request.** Kinds `kernel-type-mismatch`, `monad-eval` and `not-implemented` in `generated/lean-kinds.json`. **What the chapter does now.** The sidecars say `expect = "error unclassified"`.

## 4. Engine owner: the `import Lean` advice in demo output (not blocking)

**Evidence.** Every `generated/out/44-writing-tactics/demos/*.txt` ends with "advice: banned construct in graded work: `import Lean`; a file that imports more than `Init` and `Std` can run code of its own …" (`Prove.freeFileAdvice`), so each `:::read-the-error` and `:::expected` of chapters 43 and 44 shows it.

**Request.** Let a sidecar's `imports` (for example `imports = ["Init", "Lean"]`) silence the advice for the imports it lists, or drop the line from `generated/out/` for files under `chapters/43-*` and `chapters/44-*`. **What the chapter does now.** Nothing; lessons say once, in 44-01, why the line appears.

## 5. Engine owner and site owner: math-lens Mastery items under `math/chapters/44-*` (not blocking)

**Evidence.** `Common.Paths.resolveItem` finds an item in the chapter folder of the chapter's default package only (`findChapterDir` tries the other package only when the first has no folder), so `44-0L-ex2m` placed under `math/chapters/44-writing-tactics/exercises/` would not resolve while `chapters/44-writing-tactics/` exists. `site/build.mjs` reads `math/chapters/*` as chapters with their own `chapter.json`.

**What the chapter does now.** Every math-lens item of chapter 44 is core (divisibility, products, `Nat.gcd`, course-defined notions) and lives in the core folder; none needs Mathlib. **Request (for chapters 40 to 45).** Decide whether math-lens Mastery items that need Mathlib are supported, and if so have `resolveItem` fall back to the other package's folder for the same chapter number, and have the site attach those items to the core lesson.

## 6. Integrator: `requires` for 44-02 and 44-05 (applied)

**Evidence.** On the scratch copy, the 44-03 spike item that used `grind` was refused ("`grind` is introduced in 10-03, a lesson that not every path through lesson 44-03 takes") until the lesson's `requires` listed `10-03`; then check 12 accepted it. `#[…]`, `a[i]!` and `Array` come from 09-06, which the math-express variant skips; the Lean API takes arrays everywhere (`mkAppM` takes `Array Expr`).

**Applied in `chapter.json`.** 44-02 `requires: ["09-06"]`, 44-05 `requires: ["10-03"]` (44-01 keeps `["02-06"]`). The closure step then inserts 09-06 and 10-03 before chapter 40 on that variant. **Alternative** if the integrator prefers no extra lesson: `also_introduced_in` entries at 44-02 on `mastery-math` for `Array`, `#[…]`, `a[i]!`, `Array.push`, `Array.size`, with a one-sentence introduction in 44-02.

## 7. Integrator and owner: `elab` first appears in 44-02, in its term form (deviation from CURRICULUM)

**Evidence.** The graded worker does not run an `#eval` that can reach `IO`; a `MetaM` `#eval` is one, so a `#guard_msgs` test around it fails in a graded file ("warning: this `#eval` was not run while your file was checked: it does `IO` …"). A learner `MetaM` function called from a course-supplied `elab` does not work in the starter either: a declaration that holds `sorry` gets no compiled code, and the supplied elaborator fails with "Tactic `….tacticUse_swap_proof` has not been implemented" (`demos/SorryInElab.lean` pins the same message). The only way learner `MetaM` code runs during grading is inside an elaborator the learner writes, in a GAP of commands.

**Applied.** 44-02 introduces `elab` in its term form (`elab "swap% " h:term:max : term => …`), so the lesson's `whnf`, `inferType`, `isDefEq` and `mkAppM` items can be graded by the theorems that use the elaborator. 44-03 keeps "a first tactic": the tactic form, goals and metavariables. 44-01's items are pure functions on `Expr`, graded by hidden theorems the kernel evaluates (`decide`). **Request.** Update the 44-02 line of `CURRICULUM.md`: "… syntax quotations; a first term elaborator with `elab` (I127, generated; I4402)". Fixer round 1 extends this: the Figures lines of `CURRICULUM.md` for chapter 44 should list the chapter's own figures as `figures/figures.json` registers them: I4402 and I4407 (44-02), I4403 (44-03), I4404 and I4408 (44-04), I4405 and I4406 (44-05), besides I126 to I129. `CURRICULUM.md` also lists `elab` at 44-03; the lessons introduce it at 44-02. The chapter does not edit `CURRICULUM.md`.

## 8. Integrator: figure identifiers I4400 to I4409

Chapter 44 registers new concept figures in I4400 to I4409 so that parallel builders do not clash. Registered now in `figures/figures.json` and `chapter.json`: I4402 (44-02, from syntax to a checked term) and I4405 (44-05, who checks an extension's claim). I127 gains a 44-01 placement (the goal's `Expr` tree is first drawn where `Expr` is introduced; 44-02 revisits it). Lesson builders may add I4403 (44-03, which local context a tactic sees) and I4404 (44-04, who does the work: the term or the kernel) in the same way.

## 9. Chapter 43: what chapter 44 assumes

Chapter 44 assumes that chapter 43 introduces, on every Mastery path: `macro` and `macro_rules` and learner-defined tactics (`macro-defined`, 43-03), the tactic quotation `` `(tactic| …) ``, `syntax` and `declare_syntax_cat` (43-04), and the term quotation `` `(…) `` (43-03 or 43-04). If 43's rows leave out `` `(…) ``, add it to 44-02's row instead. 44-03 shows `elab_rules` as the elaborator twin of `macro_rules` after `syntax`, as 43-03 shows `macro` as `syntax` plus `macro_rules`.

## 10. The `reflect` capstone: names to keep

44-04's worked example (`examples/DecideProp.lean`) uses `Formula` with constructors `atom`, `and`, `imp`; `Formula.eval` (over `List Prop`), `Formula.evalB` (over `List Bool`), `assignments`, `Formula.taut`, `sound`, `atomIndex`, `reify`, and the tactic `decide_prop`. The capstone's `taut` should extend these names (adding `or`, `not`, `iff`, `tru`, `fls`), so that its README can say "start from 44-04". Leaving `↔` and `¬` to the capstone keeps it a real build. Fixer round 1 moved two things into `44-04-ex2`: the closed form (introducing leading `Prop` binders) and a refusal that names a falsifying row (`Formula.falsifier`). Fixer round 2 moved both out of the Core into the Stretch `44-04-ex3` (`DecidePropClosed.lean`), and the Core's `decide_prop` now runs `Lean.Meta.check` on its term before it compares types; the capstone can build on all three.

## 11. Chapter integrator (2026-12-08): what is left once the rows land

**Evidence.** Scratch copy `.prove-out/scratch/int44/course` (an rsync of the repository, deleted after the run). Rows added to the copy's `generated/schedule.constructs.json` for the registered syntax only: 43-02 `notation`, `infix`; 43-03 `macro`, `macro_rules`, `syntax`, `` `(tactic| …) ``, `` `(…) ``; 43-04 `declare_syntax_cat`; 44-01 `(← e)`, ``` ``n ```, `m!`; 44-02 `elab`; 44-03 `elab_rules`. `search = true` was added to every chapter 44 `check.toml` in the copy, standing in for the library-constant rows and registry entries of §1. Then `./prove --root <copy> dev constructs` and `./prove --root <copy> check <ID> --reference` for all 26 items.

- 11 items passed outright: 44-01-ex1, -ex2, -ex2m, -st; 44-02-ex1, -st; 44-03-st; 44-04-ex1, -st; 44-05-ex1, -st (44-04-ex1, 44-02-st, 44-03-st, 44-04-st and 44-05-st also pass on the real tree).
- 13 items failed only on two unregistered kinds: `termThrowError__` (`throwError m!"…"`; open-44-gate-requests §1, open-44-04-reflection-requests §1, open-44-03-requests §1) and `quotedName`/`name` (`` `mp ``, `` `left ``, `` `h ``; open-44-03-requests §1). In the copy, rewriting those two spellings to `Lean.throwError m!"…"` and `(Lean.Name.mkSimple "mp")` made all 13 pass every check, hidden suites included: 44-02-ex2, -ex2m; 44-03-ex1, -ex2, -ex2m, -ex3; 44-04-ex2, -ex2m; 44-ai1; 44-gate; 44-gate-twin; 44-mx; 44-review.
- 44-05-ex2 and 44-05-ex2m fail only on `grindPattern` (§2); no spelling avoids it.
- With the same copy, `CI_LINT_ROOT=<copy> node scripts/ci/gate-attacks.mjs --only 44`: "21 attacks run, 0 accepted variants run, 0 failed"; M1 is refused on `constructs_deny` (`cmd-macro`, `quot-tactic`) alone.

**So the blocking list is:** the rows of §1 (syntax and constants), registry entries for the §1 constants, and three registry kinds: `Lean.termThrowError__`, `Lean.Parser.Term.quotedName` (its atom reported as `name`), `grindPattern` (with `simproc`, §2). Nothing else in the chapter's graded items is refused.

## 12. Engine owner: a `meta` hidden suite cannot check a message (not blocking; fixer round 2)

**Evidence.** `Prove.Dev.Gen.metaHiddenProblems` refuses `example`, `#guard`, `#eval`, `#check` and `#print` in the hidden fragment of a `meta` item, and the test `t.startsWith (k ++ "_")` refuses `#guard_msgs` too, because check 16 cannot lock a command (a learner `macro_rules` could rewrite it). So no hidden check can pin the text of a refusal. Round 2 review found that `44-04-ex2` and `44-04-ex2m` stated message requirements that nothing graded.

**What the chapter does now.** Each refusal the Core asks for is graded as behaviour, by named theorems that close their goal another way after `fail_if_success <tactic>`: `44-04-ex2` refuses `p → q`, `Nat → True → True` and (a `def`) `Nat → Nat`; `44-04-ex2m` refuses two products of different factors, an inequality, and `x = x` over `Int`; `44-03-ex2m` refuses `a ∣ c * a`; `44-04-ex3` refuses `∀ p q : Prop, p → q`. The wording of the Stretch's refusal, which must name a row, is self-checked: its README says so, and the hidden suite grades `Formula.falsifier` itself on literal formulas. **Request.** A lockable message check for `meta` hidden suites, for example a named theorem whose statement is `True` and whose proof is a course-supplied tactic `guard_msg_of (tac) "substring"` defined in the engine's hidden prelude, or `#guard_msgs` lines that check 16 compares against the protected fragment as text.

## 13. Engine owner: `names_used` cannot require that a constant does the work (not blocking; fixer round 2)

**Evidence.** Round 2 review showed that a dead beta-redex satisfies `names_used`: in `44-04-ex1`, a proof `(fun _ => direct_proof) (ReflectByHand.sound …)` uses `ReflectByHand.sound` in its elaborated term, so the check passes although the decider does no work. The round 1 comment in the item's `check.toml` claimed the opposite.

**What the chapter does now.** The claim is gone from the `check.toml` comment and the README; the README asks for the single application of `sound` the lesson shows and says that the check cannot tell whether `sound` does the work. A hidden check cannot express the shape of a proof term in that item (it has no `import Lean`). **Request.** A key such as `names_head = { peirce_by_hand = "ReflectByHand.sound" }`: the head constant of the proof term, after `instantiateMVars`, beta-reduction and the leading `fun` binders, must be the named constant.

## Engine owner resolution (Mastery fixes, 2026-12-09)

Engine sections in this round's list:

- **§3 Message kinds: done** for two of three: `kernel-type-mismatch` and `monad-eval` (`tools/registry/core/KindsMeta.lean`). Chapter applied: `demos/AssignUnchecked`, `demos/LyingSimproc` and `demos/EvalTacticM` now `expect` them. **`not-implemented`: ruled no.** Lean gives the message no tag and its text starts with the generic "Tactic `", so a prefix rule would also catch other tactics' failures; `SorryInElab` keeps `error unclassified`. Two more demos changed verdict for a good reason: `demos/GoalListBookkeeping` and `demos/KernelRunsTaut` pin a kernel refusal with `#guard_msgs`, and Lean keeps the refused theorem as an axiom; `./prove` now reports it as `#print axioms` does, so their sidecars `expect` "axioms GoalListBookkeeping.forgot" and "axioms KernelRunsTaut.claim" (`./prove check chapters/44-writing-tactics/demos`: 0 not met).
- **§4 The `import Lean` advice: done.** A sidecar's `imports` silences the free-file advice for the modules it lists; a demo sidecar with `imports = ["Init", "Lean"]` prints no such line. The chapter adds the key to its demo sidecars and regenerates its facts to drop the line from `generated/out/`.
- **§12 A message check in a `meta` hidden suite: deferred** (a design is needed that check 16 can lock; about 40 lines).
- **§13 `names_head`: superseded.** `names_used` now reads the proof after beta reduction (selftest row 312), so `(fun _ => direct_proof) (ReflectByHand.sound …)` no longer counts as a use of `sound`; the item's README can say the check refuses that shape.

## Integrator resolution (Mastery fixes, 2026-12-09)

- **§1, §1a landed** as rows at 44-01 to 44-05 with registry entries and `#check` demos (`tools/registry/core/Constructs.lean`) for every library constant, with these corrections: `Lean.MonadLCtx.getLCtx` for `Lean.getLCtx` (open-44-03 §2), `Lean.ToExpr.toExpr` for `Lean.toExpr` and `Eq` at 44-01 (open-44-04 §2), `Dvd.dvd` at 44-01 (open-44-01-dvd-dvd-row), `throwError` (kind `Lean.termThrowError__`) at 44-02, the name literal `` `n `` (`Lean.Parser.Term.quotedName`, its `name` atom judged with it) with `Unit` and `Iff` at 44-03, `Lean.MVarId.admit` at 44-05 (open-44-gate-requests §1, §2).
- **§1b:** no `also_introduced_in` for `List.filter`/`List.head?`; Mastery items avoid them, as `44-04-ex3` does.
- **§2:** registry entries `simproc` (`Lean.Parser.«command__Simproc__[_]_(_):=_»`) and `grind_pattern` (`Lean.Parser.Command.grindPattern`), counted, at 44-05; both are in `Gap.metaStarts`.
- **§2b:** learner-declared term syntax is file syntax (open-43-engine-requests §1), available from 43-02.
- **§6:** the `requires` entries are confirmed (closure on the math-express variant).
- **§7:** confirmed by the integrator; CURRICULUM §4.7's 44-02 line now names the term `elab`, 44-03 the tactic form and `elab_rules` (owner to confirm the deviation).
- **§8:** the chapter's figures are in CURRICULUM's chapter 44 lines; AUTHORING §4.10 now states the per-chapter block rule (I4400 to I4409 for chapter 44).
- Verdicts: `./prove check 44 --reference` 31 passed, 0 not met; `--gate 44` and twin goal met; `gate-attacks --only 44 --core` 48 attacks, 0 failed (the gate's name-based `constructs_deny` still refuses every cheat; check 12's rows do not lift it). §3 to §5 and §12, §13 are engine items.
