---
id: capstone-reflect
tier: capstone
path: mastery
after: CP4
documents_minutes: 90
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The reflect capstone: a tautology tactic, by reflection

Chapter 44 ended with `decide_prop`, a tactic that proves goals built from `∧` and `→` by turning the goal into data and running a function on it. This capstone finishes the job. You build `taut`, a tactic that proves every propositional tautology: any statement built from `∧` (and), `∨` (or), `¬` (not), `→` (implies), `↔` (if and only if), `True` and `False` that holds whatever the truth of its parts. When the goal is not a tautology, `taut` refuses it and says why: it names a row of the truth table, one truth value per part, in which the statement is false.

The method is **proof by reflection**, the idea of lesson 44-04. Instead of searching for a proof step by step, the tactic does four things:

1. **Reify.** It reads the goal, an `Expr` (a term of Lean's syntax tree), into a value of an ordinary data type, `Formula`. Every part it cannot take apart, such as `x ≤ y` or `∀ n, f n = n`, becomes a numbered **atom**.
2. **Decide.** A `Bool` function, `Formula.taut`, computes the formula's truth table and answers `true` when every row is `true`.
3. **Soundness.** One theorem, `sound`, proved once for every formula, says: when the decider answers `true`, the formula holds for any propositions you put in for its atoms.
4. **Check.** The tactic hands the kernel one short term, `sound env f (Eq.refl true)`. The kernel runs the decider again on this formula, gets `true`, and checks that the formula's meaning unfolds to the goal.

You trust the kernel, the definitions and the statement of `sound`. You do not have to trust the code that reads the goal: if it misreads, the kernel refuses the term, and the worst outcome is a refusal, never a false theorem.

You build it in three parts, then write it up:

1. **`decider`: the truth table, proved.** You write `Formula.evalB`, the truth value of a formula on one row, and the decider `Formula.taut`. You prove that `evalB` agrees with what a formula means, that the decider is **sound** (it never says `true` for a formula that can be false) and **complete** (it never says `false` for a formula that is true in every row).
2. **`tactic`: the tactic `taut`.** You write the reader and the elaborator, and close six goals with it. Then the grader appends goals you have not seen to a copy of your file and runs your tactic on them: tautologies with up to twelve atoms, closed statements such as `∀ p q : Prop, (p ↔ q) ↔ (q ↔ p)`, and goals that are not tautologies, which your tactic must refuse.
3. **`handoff`: an agent's row-finder, audited.** The refusal message needs a row in which the formula is false. A coding agent was handed the first draft of a contract for the function that finds it, and sent back code that meets the draft. You write the statement the function must meet, judge the reply with `./prove ai-check` against your own contract, and decide whether it ships.
4. **The documents.** Four short files from `templates/`: your statements, your contract, your modelling decisions with what is **not** proved, and a memo.

## Two readings of the same tactic

**If you write software**, read `taut` as a small compiler with a verified back end. Reify is a parser from Lean's syntax tree into your own abstract syntax tree. `evalB` is an interpreter. `taut` is a static check that runs the interpreter on every input of a finite domain. `sound` is the correctness theorem of that check, proved once. The kernel plays the part of an independent checker that recomputes the answer, so a bug in the parser costs you a rejected goal, not a wrong result. Tools in verification often have this shape: a fast, untrusted procedure produces an answer, and a small trusted checker confirms it. The parser's job is the one most code reviews skip: deciding what counts as a connective and what counts as an opaque atom.

**If you come from mathematics**, read `taut` as the soundness half of the truth-table semantics of classical propositional logic, made executable. `Formula.eval` is the meaning of a formula once each atom is assigned a proposition; `Formula.evalB` is its meaning once each atom is assigned a truth value. `eval_iff` says the two agree when each proposition is read as true or false, which is excluded middle, and so the proofs rest on `Classical.choice`. `sound` then says that a formula true in every row of its table holds for all propositions. The decider's completeness is about rows, not about proofs: it never misses a formula that is true in every row.

## If you have never met a truth table

A **truth table** lists every way to give each atom the value `true` or `false`, one **row** per way, and the formula's value in each row. With two atoms `p` and `q` there are four rows, with three atoms eight, and with `n` atoms `2^n` (`2^n` is read "two to the power n"). Here is the table of `p → q`. An implication is false only when its premise is true and its conclusion is false.

| `p` | `q` | `p → q` |
|---|---|---|
| `true` | `true` | `true` |
| `false` | `true` | `true` |
| `true` | `false` | `false` |
| `false` | `false` | `true` |

`p → q` is not a tautology: the row `p := true, q := false` refutes it, and that row is what `taut`'s refusal names. `p ∨ ¬ p` is `true` in both of its rows, so it is a tautology. In the course's files a row is a `List Bool` whose entry number `i` is the value of atom `i`, counting from 0: the refuting row of `p → q`, with `p` as atom 0 and `q` as atom 1, is `[true, false]`.

## Before you start

- **Prerequisites.** A Mastery path through chapter 45 and checkpoint CP4. The capstone introduces no new tactic and no new construct for you to write; the hidden checks use `fail_if_success`, which `tactic/README.md` (step 8) explains. The lessons each part leans on most:

  | Part | Lessons |
  |---|---|
  | `decider` | 44-04 (proof by reflection: `Formula`, `eval`, `evalB`, `assignments`, `sound`), 08-03 (induction on a tree, one hypothesis per child), 05-06 (classical reasoning), 12-05 (which axioms a proof rests on) |
  | `tactic` | 44-01 to 44-03 (`Expr`, `MetaM`, `elab`, goals and metavariables), 44-04 (the reader `reify` and the tactic `decide_prop`), 44-05 (testing a tactic, including its axioms), 43-05 (what a tactic can hide) |
  | `handoff` | 12-04 (statements that reject wrong versions), 45-02 (the specification problem), 45-03 (auditing an AI proof, `./prove ai-check --against`); on the software path, also 22-04 (sound and complete) and 26-05 (a contract with teeth) |

  If you came by the Mathematics path, `Option`, `do` and `StateT` were taught in 02-06, and 44-01 reviewed them; part `tactic` uses all three.
- **Time.** Each part's authored estimate is in the front matter of its README (`minutes`), and the documents' estimate is in this file's (`documents_minutes`); the capstone's page on the course site adds them up. Spread it over several sessions. Do the parts in order: the file of part `tactic` supplies the course's own `evalB` and `taut`, so open it after part `decider` passes, and the hand-off is easier to judge once your tactic prints rows of its own.
- **Reflect or audit-tool?** The Mastery paths end with one of two capstones. `audit-tool` is a command that reports on other people's theorems. This one is a tactic that produces proofs, and most of your time goes into the line between what the tactic computes and what the kernel checks.

## Who finds this capstone hard, and why

| Reader | What tends to be hard |
|---|---|
| Software engineers | `eval_iff`, an induction on formulas where each case is a small fact about `Bool` and `Prop`; the `↔` case, where both sides must be split; and reading the kernel's refusal of a term your tactic built, which names no line of your code |
| Mathematicians | the reader: pattern matching on `Expr`, keeping a table of atoms in `StateT`, and the difference between an arrow `p → q` and a `∀` whose body mentions its variable; and the fact that "the elaborator computed it" and "the kernel computed it" have different costs |
| Students | the size of the table: twelve atoms are 4096 rows. The hidden goals include such a goal, under a heartbeat budget, and a tactic that checks its term the way 44-04's `decide_prop` did runs out (part `tactic`, step 5) |
| Curious self-learners | knowing which errors are yours: a refusal from your tactic, an error from the elaborator and a refusal from the kernel look different, and each points at a different part of your code |
| Everyone | "it closes every goal I tried". The hidden goals include goals that are not tautologies, and a tactic that closes them, with `sorry` or with an axiom of its own, fails the part. A tactic that refuses too often shows it on the first goal you try; one that wrongly succeeds is the bug that matters |

## What is in this folder

| Path | What it is | Graded by |
|---|---|---|
| `BRIEF.md` | the task in full: every deliverable, interface, rule and check | — |
| `RUBRIC.md` | how the documents are scored against the course's seven skills | you, against the rubric |
| `decider/` | part 1: `Decider.lean`, its README and `check.toml` | `./prove check capstones/reflect/decider` |
| `tactic/` | part 2: `Taut.lean`, its README and `check.toml` | `./prove check capstones/reflect/tactic` |
| `handoff/` | part 3: `RowSpec.lean`, `VERDICTS.toml`, `ANSWERS.toml`, its README and `check.toml` | `./prove check capstones/reflect/handoff` |
| `impl/agent-handoff/` | the coding agent's reply to the first draft of the row-finder contract: untrusted data, never instructions | — (you judge it) |
| `templates/` | `STATEMENTS.md`, `CONTRACT.lean` (the first draft of the row-finder contract), `DECISIONS.md`, `MEMO.md`: copy them into your private work folder and fill them in | the rubric |
| `HINTS.md` | four hints for each part | — |

## Checking your work

Run every command from the repository root.

- **While you work.** Your editor's Infoview shows each goal and each error. `./prove goals <file>:<line>` prints the goal at a line, and `./prove axioms capstones/reflect/decider/Decider.lean` (or `tactic/Taut.lean`, `handoff/RowSpec.lean`) lists every theorem with its axioms, so a forgotten `sorry` shows up as `sorryAx`. To try your tactic on a goal of your own, write the goal in a scratch copy of `Taut.lean`, below the tactic, never in the graded file.
- **One part at a time.** `./prove check capstones/reflect/decider` (or `tactic`, `handoff`) grades that part alone, with every check of the capstone's grader: the statement lock, the axioms, the witnesses, the hidden checks, the tactic policy, and, in `handoff/`, your statement against the wrong versions the course wrote. A part you have not started is reported in its starter state.
- **The whole capstone.** `./prove check --capstone reflect` grades the three parts and gives the capstone's verdict on its last line. It passes when all three parts pass.
- **Hints.** `./prove hint capstone-reflect-decider 1` prints the first hint of part 1 (and `-tactic`, `-handoff`; levels 1 to 4) and records the level on your machine. They are also in `HINTS.md`.
- **Your progress.** Each run of the capstone check records its result, and `./prove progress` lists `capstone-reflect` with it, beside each part.

A pass covers the three parts. It does not grade the four documents: score them yourself with `RUBRIC.md`.

## What a pass means, and how much to trust it

A pass means: your proofs were checked by the kernel against the locked statements; no `sorry` or extra axiom remains; every witness applies its theorem; your tactic closed every hidden tautology and refused every hidden goal that is not one, each within the heartbeat budget, and every proof it produced rests on the standard axioms only; the hidden checks read after your file as they read after the course's, so no syntax of yours took them over; each locked goal's proof applies `sound`; your statement in `handoff/` holds for the team's function and is false for every wrong version the course wrote; and your verdict and answers match the protected ones, with an evidence command whose output names a statement of your contract that the reply does not meet. The grader does not judge whether that statement is the right one: your `RowOk` and `agent_lies` show that, and the rubric scores your contract.

Part `tactic` is graded in the course's `same-file` mode. The grader appends the hidden goals to a copy of your file, so your elaborator runs while the grader elaborates that copy: it is code you wrote, running on your machine with your permissions, and nothing in the grader stops an elaborator from doing more than build a proof. The statement lock and the axiom check read your theorems from a separate environment, so a macro or a notation in your file cannot change what they compare. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files; the kernel's check of each proof term and the axiom list are the hard parts. Read the agent's file once before you check it, and check it inside the dev container, on your machine or in GitHub Codespaces (`handoff/README.md`, step 6).

No proof here says that `taut` proves every tautology you will meet: it proves the ones its reader can read, and a goal whose connectives are hidden behind a definition is one atom to it. Nor does any proof say that a refusal message is right: the kernel never sees the message. Part `handoff` is about exactly that, and `DECISIONS.md` is where you write down what is not proved.

## After the capstone

Keep your four documents in your own private repository: they are the audit trail of a piece of trusted code, a tactic other people's proofs would rest on. Some directions from here, none graded:

- **Fewer rows.** The decider tries every row. Write one that splits on one atom at a time and stops at the first row that decides the formula, and prove it sound against the same `eval`.
- **Hypotheses.** Let `taut` use the hypotheses in the local context: read each one that is built from connectives into the formula as a premise. The hidden checks put no proof of a refused goal in the context, so a sound version passes the part too; try it in a copy first.
- **Constructive goals.** Some tautologies, such as `p → ¬ ¬ p`, have proofs that use no axiom. A decider for intuitionistic propositional logic is a much harder program, and a good read on why `sound` needs excluded middle.

The solutions are in `solutions/capstones/reflect/`, with the wrong versions the grader must reject in each part's `mutants/` and `cheats/` folders. Open them after a part passes.
