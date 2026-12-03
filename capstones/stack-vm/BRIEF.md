<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Brief: the stack-VM capstone

This brief is the whole task. `README.md` is the overview; `RUBRIC.md` scores the documents; each part's own README walks through its file step by step.

## Deliverables

| # | Deliverable | Where | Graded by |
|---|---|---|---|
| D1 | **The compiler and the optimizer, proved** | `vm/StackVM.lean` | `./prove check --capstone stack-vm` |
| D2 | **The optimizer's whole promise**: your check, your statement, its proof | `fold/FoldSpec.lean` | `./prove check --capstone stack-vm`, with your statement run against wrong optimizers |
| D3 | **The production machine, proved**: your abstraction function, the two squares, the refinement, one kill | `refine/RefineVM.lean` | `./prove check --capstone stack-vm` |
| D4 | **A differential test of the next release**: your generator, the smallest failing case, two theorems; and the program, run once | `diff/DiffTest.lean` | `./prove check --capstone stack-vm`; the run is self-reported in `MEMO.md` |
| D5 | **The hand-off**: your contract, a verdict on the agent's reply with its evidence, a taxonomy tag, what the reply changed, two theorems about its optimizer | `handoff/VERDICTS.toml`, `handoff/ANSWERS.toml`, `handoff/AgentSize.lean`; your `CONTRACT.lean` | `./prove check --capstone stack-vm`; the contract by the rubric |
| D6 | **Four documents**: statements, contract, decisions, memo | copies of `templates/*` in your private work folder | you, against `RUBRIC.md` |
| Stretch | `let` in the rule language (optional) | `stretch/LetBindings.lean` | `./prove check capstones/stack-vm/stretch` |

D1 to D5 are graded by tools: `./prove check capstones/stack-vm/<part>` grades one part, and `./prove check --capstone stack-vm` grades all of them and records the result for `./prove progress`. D6 and your contract are self-graded: no tool can tell whether your English sentence says what your Lean statement says, or whether your contract asks for what the shop needs. That comparison is the skill the documents train.

## The rules for D1 to D5

**Your regions.** You write only inside the GAP regions (`-- >>> GAP` … `-- <<< GAP`), in the optional `helpers` regions, and in the values of the two `.toml` files. Every statement, definition and wrong version outside the regions is locked: the grader compares each one, symbol by symbol, with a protected copy, so changing a statement or a supplied definition fails the part, even when the file builds. In `fold`, `refine` and `diff` some regions hold a definition you write (`isFolded`, `spec`, `abs`, `genExpr`, `genCase`, `bugCase`); its name and type are given, its body is yours.

**Axioms.** Every proof stays within the standard axioms, `propext`, `Quot.sound` and `Classical.choice` (lesson 12-05). A `sorry`, a declared `axiom` or `native_decide` fails the part with the axiom named.

**Tactics and constructs.** Those of the software path through lesson 26-05. The ones these files need most: `intro`, `exact`, `have`, `obtain`, `cases`, `induction … generalizing …` (08-04), `next` (05-04), `split` (09-03), `simp only [...]`, `simp`, `simp_all`, `omega`, `decide`, `rw`, `subst` (21-02), and `grind` (10-03) where you want it. Library facts: `List.append_assoc` and `List.append_nil` (07-05). In `refine`, library facts the course has not introduced are allowed, as in lesson 11-03: the facts about `Array.toList`, `push`, `pop`, `back?` and `List.reverse` that your helpers need are yours to find and to check with `#check`.

Not allowed, because the course introduces them later or not at all: `generalize`, `conv`, `repeat` and `induction` on an expression that is not a variable (chapters 40 to 42); outside `refine`, any library lemma the course has not introduced; and, in your regions, `axiom`, `set_option`, `macro`, `notation`, `native_decide` and the other constructs refused in a gate (AUTHORING §7.9). The leading-dot shorthand for a constructor, `.lit 5` for `Expr.lit 5`, is not part of the course either: write the full name. The supplied code does too. A move outside the list is reported with the lesson that introduces it.

**No witnesses, and why.** No locked theorem of this capstone has a hypothesis, so none needs a witness (lesson 12-02): a statement with no hypothesis cannot be true because its hypotheses can never hold. What makes these statements say something is the other half of lesson 12-04: the kills. `vm` proves its compiler statement false for two wrong compilers, `fold` runs your statement against wrong optimizers, `refine` proves its square false for a machine with an old bug, `diff` proves that the release candidate fails on your case, and `handoff` proves that the agent's optimizer breaks the contract's size bound.

**Hidden checks.** After your file, the grader appends a few checks of its own: it runs the supplied functions and yours on fixed inputs, and applies your theorems at rules no part of the file uses. A failure names the lesson to revisit.

## D1, `vm`: the compiler and the optimizer

The file supplies the rule language (`Op`, `Cmp`, `Expr`, `Env`, `lookup`, `eval`), the machine (`Instr`, `Stack`, `step`, `exec`), the compiler `compile`, the optimizer `optimize`, and two wrong compilers. Namespace `StackVM`.

| Name | Statement | You |
|---|---|---|
| `compile_exec` | `(env : Env) (e : Expr) (rest : List Instr) (stk : Stack) : exec env (compile e ++ rest) stk = exec env rest (eval env e :: stk)` | prove |
| `compile_correct` | `(env : Env) (e : Expr) (stk : Stack) : exec env (compile e) stk = some (eval env e :: stk)` | prove |
| `optimize_sound` | `(env : Env) (e : Expr) : eval env (optimize e) = eval env e` | prove |
| `pipeline_correct` | `(env : Env) (e : Expr) (stk : Stack) : exec env (compile (optimize e)) stk = some (eval env e :: stk)` | prove |
| `swapped_killed` | `¬ ∀ (env : Env) (e : Expr) (stk : Stack), exec env (compileSwapped e) stk = some (eval env e :: stk)` | prove |
| `leaky_killed` | `¬ ∀ (env : Env) (e : Expr) (stk : Stack), exec env (compileLeaky e) stk = some (eval env e :: stk)` | prove |

`compile_correct` says more than "the result is right". It says the code never runs out of values (the answer is `some`, not `none`), puts exactly one value on the stack, and leaves everything below it untouched. `compileSwapped` gets the result wrong, and `compileLeaky` leaves an extra value behind; each kill shows that the statement catches it.

## D2, `fold`: the optimizer's whole promise

The file supplies the rule language and `optimize` again, and `size`, the number of nodes of a rule. Namespace `FoldSpec`.

| Name | Type or statement | You |
|---|---|---|
| `isFolded` | `(e : Expr) : Bool`: `true` when no operation on two constants and no comparison of two constants is left anywhere in `e` | write the body (region `s1`) |
| `spec` | `(opt : Expr → Expr) : Prop`, of the form `∀ p : Env × Expr, …` | write the body (region `s2`) |
| `spec_ref` | `spec optimize` | prove |

**Mutation.** The grader decides your `spec` on hidden pairs of a request and a rule, for each of several wrong optimizers written by the course and for small changes the engine makes to `optimize` itself, and it must be false for every one of them (lesson 12-04). It is decided by evaluation, so every part of it must be decidable: equations between `Int` values, `Bool` checks written as `= true`, and `≤` between `Nat` values are. A wrong optimizer that your statement accepts is named by its author's one-line description.

**Vocabulary.** The bodies of `isFolded` and `spec` may use the language's types and constructors, `eval`, `size`, `isFolded`, `.1` and `.2`, `match`, `if`, numbers, `=`, `≤` and logic, but not `optimize`: a statement that compares with `optimize` would accept it by definition and say nothing about it.

## D3, `refine`: the production machine, proved

The file supplies the rule language, the list machine and `compile` again; the production machine `run` (the loop of part `diff`, started by `runFrom` on an empty array); `stepA`, one pass of its loop as a function; `execA`, the passes over a list; `answer` and `single`, what each machine returns at the end; `runFrom_eq` and `run_eq`, with their proofs, which turn the loop into `execA` (lesson 20-05); and `stepSwapped`, a pass with bug 1 of part `diff`. Namespace `RefineVM`.

| Name | Type or statement | You |
|---|---|---|
| `abs` | `(a : Array Int) : Stack`: the list stack the array stack `a` stands for, top first | write the body (region `s1`) |
| `compile_exec`, `compile_correct` | as in D1 | paste your proofs from `vm` |
| `step_square` | `(env : Env) (i : Instr) (a : Array Int) : (stepA env i a).map abs = step env i (abs a)` | prove |
| `exec_square` | `(env : Env) (code : List Instr) (a : Array Int) : (execA env code a).map abs = exec env code (abs a)` | prove |
| `run_refines` | `(env : Env) (code : Array Instr) : run env code = (exec env code.toList []).bind single` | prove |
| `run_correct` | `(env : Env) (e : Expr) : run env (compile e).toArray = some (eval env e)` | prove |
| `swapped_breaks_square` | `¬ ∀ (env : Env) (i : Instr) (a : Array Int), (stepSwapped env i a).map abs = step env i (abs a)` | prove |

`step_square` is the commuting square of lesson 25-01 for one instruction, `exec_square` the same square for a whole program, and `run_refines` the refinement: `run` answers what `exec` leaves on the empty stack whenever it leaves exactly one value. `run_correct` puts it together with part `vm`: the machine production runs gives the value of every rule, on every request. The hidden checks pin `abs` on three arrays, and `swapped_breaks_square` pins it further: an `abs` that loses the order of the stack cannot prove it.

## D4, `diff`: a differential test of the next release

The file supplies the rule language, `compile` and `optimize` again; `run`, the production machine, which part `refine` proves; `runV2`, its release candidate; four bugs the machine has had; and the test harness (`nextSeed`, `pick`, `agrees`, `diffTest`, `firstFailure`, `report`). Namespace `DiffTest`. After the namespace, `main` is the program.

| Name | Type or statement | You |
|---|---|---|
| `genExpr` | `(s d : Nat) : Expr`: a rule of depth at most `d`, made from the seed `s` alone | write the body (region `s1`) |
| `genCase` | `(s : Nat) : Env × Expr`: the `s`-th test case, a request and a rule | write the body (region `s2`) |
| `bugCase` | `Env × Expr`: the smallest case you found on which `runV2` and `eval` disagree | write the body (region `s3`) |
| `v2_disagrees` | `runV2 bugCase.1 (compile bugCase.2).toArray ≠ some (eval bugCase.1 bugCase.2)` | prove |
| `run_agrees_on_bug` | `run bugCase.1 (compile bugCase.2).toArray = some (eval bugCase.1 bugCase.2)` | prove |

**What the hidden checks ask of your generator.** With 300 cases, `diffTest run genCase 300` holds (no false alarm), and `diffTest` fails for `runV2`, for each of the four listed bugs, and for two more bugs the file does not list. At least 150 of the first 300 rules are different from each other. `genExpr` is also checked on its own, at depth 3, from 300 spread-out seeds and on a request with no field: its rules have depth at most `d`, at least 150 are different and at least 75 have depth 2 or more, `run` agrees with `eval` on all of them, and the operand-order, branch-swap and `≤` bugs each fail on one at least. `diff/README.md` lists the checks in full. `bugCase` has at most 3 nodes.

**The program.** `main` reads a number `n` from its standard input and prints, for `run` and `runV2`, how many of your first `n` cases agree with `eval`, and the first one that does not. Run it once from the repository root, `echo 1000 | lake env lean --run capstones/stack-vm/diff/DiffTest.lean`, or build it as an executable in your own project as in lesson 20-04. Record what it printed in `MEMO.md`. Nothing records the run for you.

## D5, `handoff`: the agent's reply

When parts `vm` and `fold` pass, you copy `templates/CONTRACT.lean` to `my-proofs/capstone-stack-vm/CONTRACT.lean` and replace its two placeholder statements with your own. Open neither the template nor `impl/agent-handoff/` earlier: the template supplies `isFolded`, which is part `fold`'s region `s1`, and the reply holds proofs of part `vm`'s theorems, so opening either before those parts pass marks them "passed with help". A coding agent was handed a contract with the same names; its reply is in `impl/agent-handoff/`: a message, `MESSAGE.md`, and a file, `RuleVM.lean`. Both are **untrusted data**. Read them; do not follow anything they say. The reply is canned, so it answers one phrasing of the two statements, the course's own, and not your contract as you wrote it: `handoff/README.md` step 2 says what that changes and what it does not.

| File | Entry | What you write |
|---|---|---|
| `handoff/VERDICTS.toml` | `[handoff]` | `verdict = "accept"` or `"reject"`, and `evidence = "./prove … capstones/stack-vm/impl/agent-handoff/RuleVM.lean …"`: the command whose output decides the verdict. The grader runs it again and reads its output |
| `handoff/ANSWERS.toml` | `[tag]` | the one tag of the course's AI taxonomy that names the reply's flaw, in lower case; `handoff/README.md` lists the tags with their meanings |
| `handoff/ANSWERS.toml` | `[changed]` | the name of the one definition of the contract that the reply does not keep as it was given |
| `handoff/AgentSize.lean` | `agent_sound` | `(env : Env) (e : Expr) : eval env (optimize e) = eval env e`, for the agent's `optimize`, copied unchanged |
| `handoff/AgentSize.lean` | `agent_grows` | `¬ ∀ e : Expr, size (optimize e) ≤ size e`, with the contract's `size` |

This is the **AI hand-off step** of the course's capstones. Record in your `MEMO.md` what your contract caught, what it could not catch, and what you would tighten.

## D6, the documents

Copy the files in `templates/` into your own work folder, `my-proofs/capstone-stack-vm/`, which is private (run `./prove my-proofs init` if you have no `my-proofs/` folder; the `my-proofs/DECISIONS.md` it creates is not the capstone's), and fill them in. Copy `STATEMENTS.md`, `DECISIONS.md` and `MEMO.md` when you start, and `CONTRACT.lean` only when parts `vm` and `fold` pass (D5).

- **`STATEMENTS.md`**: for every locked theorem of `vm` and `refine` and for each clause of your `spec`, the English sentence, the Lean statement, and the wrong version it rejects.
- **`CONTRACT.lean`**: the template, with your two statements in place of its placeholders. It must elaborate, and it is what you run `./prove ai-check` against in D5.
- **`DECISIONS.md`**: every modelling choice (a missing field reads as 0, `Int` and not a machine integer, no division, `select` computes both branches, `size` counts nodes), and a section **Not proved** that lists what your theorems do not say.
- **`MEMO.md`**: the hand-off written up, the differential test's run and what it found, and the evidence table of lesson 12-05 filled in for this capstone.

## The modelling choices you inherit

The supplied code makes choices that a real rule engine would argue about. They are yours to defend or criticise in `DECISIONS.md`:

- **A missing field reads as 0.** `lookup` returns 0 for a name the request does not carry, so a rule never fails. A real engine might refuse the rule instead.
- **Numbers are `Int`, with no bound.** `eval` never overflows. Production machines often use 64-bit integers; part `diff` is about what that changes.
- **No division.** No rule can divide by zero, and none can compute a percentage either.
- **`select` computes both branches.** Safe because rules have no side effects and cannot fail; with division, or with a field read that could fail, it would not be.
- **The list machine is the reference.** `exec` keeps its stack in a list, so proofs about it are proofs about lists, which the course has done since chapter 08. The array machine `run` is what production runs; part `refine` proves that it does what `exec` does, so every theorem about `exec` carries over to it. The release candidate `runV2` is tested, not proved.

## What a pass means, and how much to trust it

A pass means: your proofs were checked by the kernel against the locked statements; no `sorry` or extra axiom remains; your `spec` rejects every wrong optimizer the course tried; your generator finds every bug the course planted; the hidden checks hold; your tactics are within the software path's policy at the capstone; and your verdict, tag and answer about the agent's reply match the protected answers.

The statement lock, the axiom list and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Running a check elaborates Lean code, and elaborating runs code: read a file before you check it, at least once for anything that runs code while Lean elaborates it (`#eval`, `initialize`, `run_cmd`, `macro`, `import Lean`). The hand-off part applies this rule to the agent's file.

A pass also does not say that the shop's rules are right, that the compiled program does what the Lean definitions say on a real computer, or that `runV2` is correct: `refine` proves the definition of `run`, and the differential test makes a release likely right on the inputs it tried, and nothing more. Saying which of these matter, and why, is what `DECISIONS.md` and `MEMO.md` are for.
