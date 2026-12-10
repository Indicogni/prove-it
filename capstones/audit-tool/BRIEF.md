<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Brief: the audit-tool capstone

This brief is the whole task. `README.md` is the overview; `RUBRIC.md` scores the documents; each part's own README walks through its files.

## Deliverables

| # | Deliverable | Where | Graded by |
|---|---|---|---|
| D1 | **The tool**: the attribute `@[audited]` and the command `#audit`, printing the report below for one theorem or for every theorem of a file | `tool/Audit/Attr.lean`, `tool/Audit/Command.lean` | `./prove check --capstone audit-tool` |
| D2 | **The hand-off**: the agent's reply audited, a verdict with its evidence, four answers, and three theorems that settle the findings | `handoff/WindowFix.lean`, `handoff/VERDICTS.toml`, `handoff/ANSWERS.toml` | `./prove check --capstone audit-tool` |
| D3 | **Four documents**: statements, contract, decisions, memo | copies of `templates/*` in your private work folder | you, against `RUBRIC.md` |

D1 and D2 are graded by tools: `./prove check capstones/audit-tool/<part>` grades one part, and `./prove check --capstone audit-tool` grades both and records the result for `./prove progress`. D3 is self-graded.

## D1, the tool

### The command

- `#audit n`, where `n` names a theorem: print the report of `n`. If `n` is a definition or anything else that is not a theorem, fail with the message `notATheorem n` (supplied).
- `#audit` alone: print the report of every theorem this file declares above the command, in the order the file declares them, one message each. Leave out the theorems Lean makes by itself (an `omega` proof, for example, is stored as a theorem with an internal name such as `foo._proof_1`). The rule, and the one the course's test files expect: a theorem is the file's own when `Name.isInternalDetail` is false for its name and Lean has a position in the file for it. When there is none, print `noTheorems` (supplied).

  The rule is close to "every theorem the file declares", not equal to it, in two ways. A `private theorem` is left out: Lean stores it under an internal name (`_private.…`), so `#audit` alone skips it, even a vacuous one, while `#audit` with its name still reports it. And a theorem Lean generates at a place the file wrote is kept: a field of a structure whose type is a proposition (the field `hx : 0 < x` of a structure `Pt` gives the theorem `Pt.hx`), or the lemmas `@[ext]` adds. The test files hold neither, so you may refine the rule; either way, `DECISIONS.md` is where you say what your tool does with them.

### The report

`Audit/Command.lean` supplies the structure `Report`, the function that prints it (`Report.render`), the rule that flags a theorem (`Report.flags`) and the function that sends the message (`Report.emit`). Your code fills a `Report` and calls `emit`; you never format a line yourself. This is the report of the README, field by field:

| Line | Field of `Report` | What it holds |
|---|---|---|
| `WindowLib.inWindow_mono` | `name` | the theorem's full name |
| `statement: …` | `statement` | the theorem's type, printed by Lean |
| `axioms: …` | `axioms` | every axiom the proof rests on, directly or through the declarations it uses; printed sorted, or `none` |
| `outside the allow-list: …` | (computed) | the axioms not in `allowList` = `propext`, `Classical.choice`, `Quot.sound` |
| `unused hypotheses: …` | `unused` | the hypotheses the proof never uses, in the order the statement binds them (the definition is below) |
| `vacuity: …` | `vacuity` | what the probe found (below) |
| `audited: yes` or `no` | `audited` | whether the theorem carries `@[audited]` |
| `verdict: clean` or `verdict: flagged: …` | (computed) | flagged for `axioms` when an axiom is outside the allow-list, for `unused hypotheses` when one is unused, for `vacuous` when the probe found a contradiction |

`emit` sends the report as **information**, except when the theorem is marked `@[audited]` and flagged: then it is an **error**.

### The checks, defined

**Axioms.** All of them, through every lemma and definition the proof uses, as `./prove axioms` lists them. A `sorry` shows up as the axiom `sorryAx`, and `native_decide` as an axiom Lean makes for that one proof.

**Hypotheses.** Open the binders at the front of the statement, as many as there are (`Lean.Meta.forallTelescope`, without unfolding any definition). A **hypothesis** is one of these variables whose type is a proposition (`Lean.Meta.isProp`). The others, such as `n : Nat` or `p : Prop`, are not hypotheses: `p : Prop` is a proposition, `p` itself is not a proof of one.

**Unused.** Take the proof (the theorem's value). First remove every **dead binding**: a `let` or `have` (in the term, an `Expr.letE`) whose variable the rest of the term never uses, working from the inside out, so that a `have` used only by another dead `have` is dead too. Then apply what is left to the statement's variables (`Expr.beta`). A hypothesis is unused when the result does not mention it. This is the check `./prove ai-check` makes; Lean's linter instead looks at the names you wrote, so `have _ := h` silences the linter and not this check.

"Used" means "mentioned in the proof term", not "needed". A tactic that reads every hypothesis it can, such as `omega` or `simp_all`, mentions them all in the term it builds: `theorem t (n : Nat) (h : 0 < n) (h' : n < 100) : 1 ≤ n := by omega` reports no unused hypothesis, although `h'` is not needed. An unused hypothesis is a strong hint; "none" is not a proof that every hypothesis is needed.

**Vacuity.** If the statement has no hypothesis, the outcome is `noHypotheses` and nothing runs. Otherwise, build the goal "for all the statement's variables, the hypotheses imply `False`", and run `probeTactic` (supplied: `intros`, then `first | contradiction | omega | simp_all`) on it, with a budget of `probeHeartbeats` (supplied: 100, in the unit of `set_option maxHeartbeats`), counted from the start of the probe:

| What happens | Outcome |
|---|---|
| the tactic closes the goal | `contradictory`: no values satisfy the hypotheses; the theorem is true of nothing |
| the tactic finishes and a goal is left, or it fails | `noContradiction`: the probe found nothing, which proves nothing |
| the budget runs out | `gaveUp`: the probe found nothing, which proves nothing, and the command goes on to the next theorem |

Only `contradictory` flags a theorem. Neither of the other two says that the hypotheses can hold: for that you need a witness (lesson 12-02).

### The attribute

`@[audited]` is a tag attribute: a theorem has it or not. Register it in `Audit/Attr.lean` as `auditedAttr` with `initialize`, and give it a validation that refuses, with the message `misplaced n` (supplied), every declaration `n` that is not a theorem.

### Required reading, and what it leaves to you

Chapter 44 wrote tactics. A command and an attribute use the same monads, one layer up, and two `Deeper` folds show one of each before you start; read both first:

- **Lesson 44-05, "A command of your own: `#axioms_of`"**: a worked command elaborator (`demos/AxiomsOfCommand.lean`) that resolves a name, refuses a definition, collects the axioms and sends a message. `#audit` with a name extends it.
- **Lesson 45-03, "What an `initialize` line registers: an attribute"**: a tag attribute registered with `initialize`, its validation, and why a file cannot use an attribute it registers (`demos/InitializeAttr.lean`). `@[audited]` is the same pattern, and the reason for the split into `Audit/Attr.lean` and `Audit/Command.lean`.

Each item below is something the folds do not show and where Lean keeps it; `HINTS.md` part `tool`, hints 2 and 3, says more.

- **The two forms of `#audit`.** The form with a name is `elab "#audit " n:ident : command => …`, as in the 44-05 fold; the form alone is a second `elab "#audit" : command => …`. One `elab` with an optional argument (`n:(ppSpace ident)?`) is how Lean's own commands often do it, but the grader does not accept the `(…)?` of a signature yet: write the two `elab` lines. `logError` sends an error, as `logInfo` sends information.
- **The constants of a file.** `getEnv` returns the environment, every constant Lean knows. `env.constants.foldStage2` folds over the constants of the current file only (the imported ones are the first stage). `ConstantInfo.isTheorem` and the pattern `ConstantInfo.thmInfo t` (`t.type`, `t.value`) read one. `findDeclarationRanges? n` gives the position where the file declares `n`, or `none` for a constant Lean made.
- **Axioms.** `Lean.collectAxioms n`, as in the 44-05 fold, walks every constant the proof of `n` uses and returns the axioms among them.
- **Terms and binders** (lesson 44-02). `forallTelescope type fun xs body => …` opens the binders as local variables `xs`. `x.fvarId!.getDecl` gives a variable's name (`userName`) and type. `Expr.beta value xs` applies a term to them. `Expr.containsFVar` asks whether a term mentions a variable. In an `Expr.letE n type value body nonDep`, the bound variable is the loose bound variable 0 of `body`: `Expr.hasLooseBVar body 0` asks whether `body` uses it, and `Expr.lowerLooseBVars body 1 1` is the body with the binding removed.
- **Running a tactic from a program** (lesson 44-03: a goal is a metavariable). `mkForallFVars xs (mkConst ``False)` builds the goal, `mkFreshExprMVar goal` makes a hole of that type, and `Lean.Elab.runTactic hole.mvarId! stx` runs the tactic syntax `stx` on it and returns the goals left, paired with the elaborator's state: `let (left, _) ← Lean.Elab.runTactic hole.mvarId! stx`.
- **A time budget.** Heartbeats count the work Lean does (lesson 42-01). The limit of the running computation lives in `Core.Context.maxHeartbeats`, in single heartbeats (so 1000 times the `set_option` number), and `withTheReader Core.Context (fun c => { c with maxHeartbeats := … }) act` runs `act` with another limit. `Core.withCurrHeartbeats act` counts from the start of `act` instead of from the start of the command. When the budget runs out, Lean throws an exception for which `Exception.isMaxHeartbeat` is true. **It is a runtime exception**: `try … catch`, and the function `tryCatch` behind it, let it through on purpose, so that a time-out is never silently swallowed. `tryCatchRuntimeEx act handler` is the function that catches it.
- **The attribute.** Register `auditedAttr` as the 45-03 fold registers `reviewedAttr`, with the name `audited` and the message `misplaced n`.

## D2, the hand-off

`handoff/README.md` walks through it. The reply to audit is `impl/agent-handoff/WindowLib.lean`; the contract it answers is `templates/CONTRACT.lean`.

| File | What you write | Graded |
|---|---|---|
| `WindowFix.lean` | the proofs of three locked theorems: the contract's `inWindow_mono`, a theorem that the reply's two hypotheses on the lengths cannot hold together, and `before_not_inWindow` without its hypothesis on the length | statement lock, standard axioms, hidden witnesses |
| `VERDICTS.toml` | `accept` or `reject`, and the `./prove` command whose output decides it, naming the reply's Lean file | against a protected verdict; an `ai-check` command is run again |
| `ANSWERS.toml` | a taxonomy tag, a theorem name, a hypothesis name, a number | against protected answers |

## The rules for D1 and D2

**Your regions.** You write only inside the GAP regions (`-- >>> GAP` … `-- <<< GAP`) and in the values of the two `.toml` files. Each region holds whole definitions. Everything outside the regions is locked: the grader compares each supplied definition and statement with a protected copy, so changing one fails the part even when the file builds. Keep the names the regions give (`refuseNonTheorem`, `auditedAttr`, `axiomsOf`, `dropDead`, `unusedHypotheses`, `probe`, `audit`, `fileTheorems`, `auditCommand`): supplied code after a region uses some of them, and the region's first line fixes each one's type. A region of `Audit/Command.lean` may hold helper definitions before the one it names, and the last region of each file holds more than its first line shows: the `initialize` line in `Audit/Attr.lean`, the two `elab` lines in `Audit/Command.lean`.

**Axioms and `sorry`.** Every definition you write builds with no `sorry`; every proof of `WindowFix.lean` stays within the standard axioms (lesson 41-05).

**What your regions may not contain.** The constructs refused in every graded file of a gate (AUTHORING §7.9: `axiom`, `set_option`, `native_decide`, `unsafe`, `partial`, `private`, `run_cmd`, and the rest), with the exceptions this capstone needs: `elab` and `import Lean` are allowed in part `tool`, and `initialize` for the one line that registers the attribute, in `Audit/Attr.lean` only (the grader refuses it in `Audit/Command.lean`). Refused in part `tool` as well, because each could change what the course's test files check: `macro`, `macro_rules`, `syntax`, `declare_syntax_cat`, `elab_rules`, `notation`, `infix`, an attribute that installs an elaborator (`@[command_elab]`, `@[term_elab]`, `@[tactic]`), running another command (`elabCommand`), and these names for reading a file or running a program: `getFileMap`, `FileMap.source`, the `fileMap` of a command's or `CoreM`'s context, `IO.FS.readFile`, `IO.FS.readBinFile`, `IO.FS.lines`, `IO.FS.withFile`, `IO.FS.Handle.mk`, `IO.FS.Handle.readToEnd`, `IO.FS.Handle.readBinToEnd`, `IO.FS.Handle.getLine`, `System.FilePath.readDir`, `IO.Process.output`, `IO.Process.run` and `IO.Process.spawn`. The grader refuses those names as you write them; a program can reach the disk in ways no list of names covers, and the next section says what that means for a pass.

**Tactics and constructs.** Those of your Mastery path, through chapter 45. Lean API names may be any that Lean has. Write constructors in full in your regions (`Vacuity.gaveUp`, `ConstantInfo.thmInfo`): the short form `.gaveUp` is refused, and the grader says so.

## D3, the documents

Copy the four files of `templates/` to your private work folder (`my-proofs/capstone-audit-tool/`, never committed) and fill them in:

- `STATEMENTS.md`: for each check of the tool, what it claims in English, what it reports on one of your own test theorems, and the wrong tool it rules out; for the three theorems of `WindowFix.lean`, the same as in every capstone.
- `CONTRACT.lean`: your copy of the contract, changed where your audit showed that the draft asks for less than the team needs.
- `DECISIONS.md`: your design choices, the inputs where the tool can be wrong, and what it does **not** check.
- `MEMO.md`: what you learned from Lean, the evidence table for the tool's findings, and the hand-off.

## What a pass means, and how much to trust it

A pass of part `tool` means: your two files build as modules with no `sorry`, use no construct the rules refuse, and give the course's report on every theorem of the course's test files, which cover each check with theorems whose verdicts are known (a declared axiom reached through a lemma, `native_decide`, a `sorry`, a dead `have` and a dead `let`, contradictory hypotheses found by each tactic of the probe, a probe that runs out of time, the order of a file, the attribute on a definition, and the agent's reply). The grader takes each expected report out of a test file before your code runs on it, and compares what your command printed with it afterwards, from outside your code.

What it does not mean. The test files are not secret: they are in `solutions/capstones/audit-tool/tool/fixtures/` in your copy of the course, and one of them audits a copy of the agent's reply that this capstone shows you. Reading them counts as help (`HINTS.md`), and the grader cannot tell a tool that audits from one built to print the right lines for the theorems those files hold. Your code also runs inside the grader's Lean process, with the powers any Lean program has there: the grader refuses the names listed above, and its other checks look at your files from outside, as always, but it cannot read the intent of every line of a metaprogram, and a program can read the disk in ways the list does not name. This is the one weaker mode of the course (`meta = "module"`), accepted for this capstone because an attribute registered with `initialize` cannot be tested any other way. Your `DECISIONS.md` and `MEMO.md` are where you say what your tool checks; the grader checks that it prints what it should on the theorems the course chose.

A pass of part `handoff` means what it means in every capstone: the statements are the course's, the proofs are checked by the kernel, the witnesses show the hypotheses can hold, and your verdict and answers match the evidence, and that evidence is a run against the contract your audit tightened.

Neither part grades your documents.
