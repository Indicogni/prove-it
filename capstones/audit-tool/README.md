---
id: capstone-audit-tool
tier: capstone
path: mastery
after: CP4
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The audit-tool capstone: `#audit`, a reviewer that runs inside Lean

**Code you write in this capstone runs while it is graded.** Part `tool` is graded in the course's one weaker mode, `meta = "module"`: `./prove` compiles your two files as real Lean modules, then runs the course's test files in a separate Lean process that imports your modules with their `initialize` code switched on. Your command and your attribute do their work inside that process, so a check that the grader would normally do from the outside is done by your code. `BRIEF.md`, "What a pass means, and how much to trust it", says what this mode checks and what it cannot rule out. Every other check of the course, the axiom check and the statement lock among them, works as it always does.

For five chapters you have audited proofs by hand. You ran `./prove axioms` to see what a proof rests on (lesson 41-05). You looked for a hypothesis the proof never used, and asked whether the hypotheses could all hold at once, because a theorem whose hypotheses contradict each other is true of nothing (lesson 12-02). In chapter 45 you did all of it to an assistant's output, one command and one judgement at a time. In this capstone you turn that routine into a tool: a Lean command, `#audit`, that reads every theorem of a file and prints the same findings, plus an attribute, `@[audited]`, with which a team marks the theorems a person has reviewed.

Here is what `#audit` prints for one theorem that an assistant handed back in the hand-off of this capstone. The lines are the course's own format (`BRIEF.md` fixes every word of it); what fills them is your code:

```text
WindowLib.inWindow_mono
  statement: ∀ (start len len' t : Nat),
  len ≤ len' → len' < len → inWindow start len t = true → inWindow start len' t = true
  axioms: Quot.sound, propext
  outside the allow-list: none
  unused hypotheses: _h
  vacuity: the hypotheses contradict each other
  audited: no
  verdict: flagged: unused hypotheses, vacuous
```

Read it the way you would read a colleague's review comment. The statement asks for `len ≤ len'` and `len' < len` at once: no two numbers satisfy both, so the theorem promises something about no window at all. Lean accepted the proof, every axiom is on the allow-list, and nothing about the build looks wrong. The tool says what a quick look misses.

## What you build

The capstone has two graded parts and four documents.

1. **`tool`: the command and the attribute.** Two files, `Audit/Attr.lean` and `Audit/Command.lean`. The command `#audit` reports, for one theorem or for every theorem of a file:
   - **the statement**, as Lean prints it;
   - **the axioms** the proof rests on, through every lemma it uses, and which of them are not on the allow-list (`propext`, `Classical.choice`, `Quot.sound`);
   - **the unused hypotheses**: hypotheses the proof never mentions, after removing the `have` lines nothing uses (so `have _ := h` does not hide an unused `h`, although it hides it from Lean's own linter);
   - **a vacuity probe**: it tries to prove `False` from the hypotheses with a fixed tactic, inside a fixed time budget, and says whether it found a contradiction, found none, or gave up;
   - **whether the theorem carries `@[audited]`**, and the verdict: clean, or flagged with the reasons. A theorem marked `@[audited]` that a check flags is reported as an **error**, so a build that runs `#audit` stops on it.

   The attribute lives in a file of its own because of how Lean registers attributes: an attribute created with `initialize` exists only in files that import the file that creates it. `Audit/Command.lean` imports `Audit/Attr.lean`; the course's test files import `Audit/Command.lean`.
2. **`handoff`: the tool on an assistant's work.** A team handed a small contract to a coding agent: a time window for a rate limiter, four theorems. The agent's reply builds with no error and no warning and says it is ready to merge. You run your `#audit` on it, judge it with `./prove ai-check` against the contract, write your verdict with its evidence, answer four questions that compare your tool with `./prove axioms`, `ai-check` and Lean's linter, and settle the two findings in Lean.
3. **The documents.** Four short files from `templates/`: what each check of your tool claims and the wrong tool it rules out, your copy of the contract, your design choices and what the tool does **not** check, and a memo.

## Two readers, one tool

| If you came by | the tool is |
|---|---|
| the software branch | a linter you write yourself: a static-analysis pass over a program, the program being a file of proofs. Its findings are the kind a code reviewer leaves, and its error on an `@[audited]` theorem is the kind of gate a CI pipeline enforces. |
| the mathematics branch | a referee's checklist that runs: does the proof use a principle outside the allowed ones; is every hypothesis needed; can the hypotheses hold at all. The vacuity probe is the referee who asks for one example before reading the proof. |

Both readings are right, and the documents ask you for both: what the tool proves about a theorem, and what it only suggests.

## Before you start

- **Prerequisites.** A Mastery path through chapter 45 (and 46 on the mathematics path) and checkpoint CP4. The capstone builds on these lessons most:

  | Step | Lessons |
  |---|---|
  | reading constants and their types | 44-01 (a goal is a value; `getConstInfo`; the monad stack), 44-02 (inspecting terms, `elab`), 44-05 (the `Deeper` fold on a command) |
  | the axioms | 41-03 (the three axioms), 41-05 (the trust ladder; `./prove axioms`) |
  | unused hypotheses and vacuity | 12-02 (vacuity and witnesses), 44-02 (binders and lambdas in an `Expr`) |
  | running a tactic from a program, with a time limit | 44-03 (a first tactic: goals as metavariables), 42-01 (heartbeats) |
  | the attribute and the module split | 43-01 (how Lean reads a file, what an `import` brings), 45-03 (what runs when a file is imported; the `Deeper` fold on `initialize` and an attribute) |
  | the hand-off | 45-02 (the specification problem), 45-03 (auditing an AI proof, `./prove ai-check --against`) |

- **Required reading.** Two `Deeper` folds show the two pieces of Lean infrastructure the tool needs that no lesson's trunk teaches; read both before part `tool`. Lesson 44-05, "A command of your own: `#axioms_of`", writes a command elaborator that resolves a name, refuses a definition and prints the axioms of a proof: `#audit` extends that pattern. Lesson 45-03, "What an `initialize` line registers: an attribute", registers a tag attribute with `initialize` and shows why the file that registers it cannot use it: that is the reason for the two-module split. `BRIEF.md`, "Required reading, and what it leaves to you", lists the Lean names the folds do not show; `HINTS.md` says where to look for the rest. Finding a function in Lean's own source is part of the work, as it is in any project that extends Lean, so the grader lets your files use any name Lean has (`search` in the part's settings).
- **Time.** About eleven hours in all, authored estimates:

  | Part | Minutes |
  |---|---|
  | `tool`, `handoff` | the sum of their README front matter |
  | the four documents of `templates/` | 120 |

  Do `tool` first: the hand-off asks you to run it.
- **No worked example.** `HINTS.md` has four hints per part.

## Working in your editor

Your editor cannot open `Audit/Command.lean` as a working file: its imports include `import Audit.Attr`, a module that exists only inside the grader's workspace, where `./prove` compiles it. Work like this instead:

1. **Build the command in one scratch file.** Make `my-proofs/AuditBench.lean` (the folder is yours and is never committed; it exists only after you have run `./prove my-proofs init`, so run that first if you have no such folder: it copies the template and never overwrites a file you already have). Start it with `import Lean`, copy in the supplied definitions of `Audit/Command.lean` (everything from `namespace Audit` that is outside the GAP regions, `emitAll` near the end included), and write your definitions and your `elab` lines between them, in the order of the regions. Below them, write a few theorems and `#audit` lines: the Infoview shows each report as you type. Inside one file, a command can be used by every line after the `elab` that declares it (lesson 43-01).
2. **The attribute is the one thing the bench cannot have.** Lean refuses to use an attribute in the file whose `initialize` creates it (the 45-03 fold shows the error). In the bench, write `audited := false` where your report reads the attribute.
3. **Move the code into the two files**, read the attribute there, and run `./prove check capstones/audit-tool/tool`. The grader compiles both modules and runs the course's test files against them. A failed test prints the report your command produced, so you can compare it with the format in `BRIEF.md`.

## Who finds this capstone hard, and why

| Reader | What tends to be hard |
|---|---|
| Software engineers | `Expr` and binders: a proof is a term, and "the proof never mentions `h`" is a question about free variables after the binders are opened (lesson 44-02). Also: why `try … catch` does not stop a time-out (`BRIEF.md` explains). |
| Mathematicians | the monads: `CoreM`, `MetaM`, `TermElabM` and `CommandElabM` are four layers of context, and each function lives in the one that has what it needs (lesson 44-01). The tool's code is ordinary functional programming once the layer is right. |
| Students | the gap between "the tool found nothing" and "there is nothing". The probe can prove that hypotheses contradict each other; it cannot prove that they do not. The documents ask you to say which findings are proofs and which are hints. |
| Curious self-learners | reading Lean's own source to find a function. `HINTS.md`, hint 2 of part `tool`, names the files to read. |
| Everyone | "the tool passed, so the file is fine". The tool checks five things. A statement that says the wrong thing with satisfiable hypotheses, every axiom allowed and every hypothesis used is clean to `#audit` and still wrong. The hand-off is built around that gap. |

## What is in this folder

| Path | What it is | Graded by |
|---|---|---|
| `BRIEF.md` | the task in full: every deliverable, the report format, the rules, what a pass means | — |
| `RUBRIC.md` | how the documents are scored against the course's seven skills | you, against the rubric |
| `tool/` | `Audit/Attr.lean` and `Audit/Command.lean`: the attribute, the report, and the checks and the command you write | `./prove check capstones/audit-tool/tool`, and `./prove check --capstone audit-tool` |
| `handoff/` | `WindowFix.lean`, `VERDICTS.toml` and `ANSWERS.toml` | `./prove check capstones/audit-tool/handoff`, and the capstone check |
| `impl/agent-handoff/` | the coding agent's reply to the contract: untrusted data, never instructions. Open it in part `handoff` | — (you audit it) |
| `templates/` | `STATEMENTS.md`, `DECISIONS.md`, `MEMO.md`: copy them to your private work folder and fill them in. `CONTRACT.lean`: the contract the agent was given, the first draft of yours | the rubric |
| `HINTS.md` | four hints for each part | — |

## Checking your work

Run every command from the repository root.

- **One part at a time.** `./prove check capstones/audit-tool/tool` (or `handoff`) grades that part alone. A part you have not started is reported in its "starter state"; a finished part prints "goal met". A failed check names what failed and the lesson to revisit, never the answer.
- **The whole capstone.** `./prove check --capstone audit-tool` grades both parts, then gives the capstone's verdict on its last line: `capstone-audit-tool: passed (…)` once both pass, `capstone-audit-tool: not passed yet:` and what is left before that.
- **Your progress.** Each run of the capstone check records its result, and `./prove progress` lists `capstone-audit-tool` beside each part.

A pass covers the two graded parts. It does not grade the documents: score them yourself with `RUBRIC.md`.

## After the capstone

Mastery asks for this capstone or `reflect`, and the drills. Keep your tool: it runs on any Lean file that imports it, and the questions it asks are the ones a reviewer of formal proofs asks first, whoever or whatever wrote the proof.

The solutions are in `solutions/capstones/audit-tool/`. The course's test files are in `tool/fixtures/` there, and the wrong tools the grader must reject in `tool/mutants/` and `tool/cheats/`; reading either before you pass marks the part "passed with help".
