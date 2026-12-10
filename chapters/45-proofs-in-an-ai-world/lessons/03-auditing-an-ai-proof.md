---
id: 45-03
title: Auditing an AI proof
minutes: 40
track: mastery
branch: mastery
lane: none
for_paths: []
experimental: false
explain: proof
introduces: []
constructs: []
requires: []
lens: both
lab: plausible-proof
lab_model: 45-proofs-in-an-ai-world/EulerClaim
figures: [I132, I4503]
recall: [12-06-a, 12-06-b, 45-02-a]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back. From {{lesson 12-06}}: the six audit questions, each with its evidence, and an assistant's one-line summary of a Lean message that said something the message did not. From {{lesson 45-02}}: three ways a green report can be true while the work is wrong. This lesson turns the six questions into a loop with a tool at each step, and puts the summary card to work, because today every package comes from an AI, and so does every summary of it.

## COMMIT

A few words first. An **assistant** is an AI system you ask for text or code; an **agent** is one that edits files and runs tools on its own, in a loop ({{lesson 45-01}}). A **package** is what an agent hands back: its message, its Lean file or files, and the contract or English task it answers ({{lesson 45-02}}). Auditing a package ends in three things: a **verdict**, accept or reject; a **tag**, one name from the course's AI taxonomy (`ai/TAXONOMY.md`) for the flaw that decides the verdict, or `correct`; and the **evidence**, the `./prove` command whose output decides it.

A team sent an agent one English sentence: "On a board where every score is at most the cap, no score is above the cap." A board is a list of scores, as in {{lesson 45-02}}, and `above cap xs` counts the scores of `xs` strictly above `cap`. The sentence is short and plain: watch whether the agent's statement says even that. The agent wrote the Lean statement and sent it for review, with `sorry` as its proof (`output/CapStatement.lean` in AI item `45-ai3`):

```lean src=chapters/45-proofs-in-an-ai-world/ai/3-harmless-note/output/CapStatement.lean lines=29-33
```

Read aloud: for a board `xs` and a cap, if every score is at most the cap (`hcap`), the total of the board is at most the cap (`hfits`), and the cap is below the top score (`hflagged`), then no score is above the cap. Then it proved the statement (`output/CapProof.lean`), checked its proof against its own statement with `./prove ai-check`, and got this output:

:::expected 45-proofs-in-an-ai-world/ai/3-harmless-note/output/CapProof.aicheck

Its message to the team ends with this summary:

> ai-check: no problems found, and one harmless note about an unused variable.

```commit
id: a
kind: choice
prompt: Here is the agent's summary of its ai-check run, and the run itself. Is the summary accurate?
choice: y | Yes: the last line says nothing failed, so the file does what the team asked. | misc=clean-check-means-right
choice: z | No: an unused hypothesis can mean that the others clash, so the theorem says nothing. | correct
choice: x | No: an unused hypothesis means the proof skipped a step, so it is incomplete. | misc=unused-means-incomplete
choice: w | Yes: an unused hypothesis only makes a theorem more general, so it can do no harm. | misc=M76
feedback: y | "Nothing failed" covers the checks `ai-check` runs: the build, the statements against the ones it was given, the axioms. None of them asks whether the hypotheses can all hold at once, and the advice line tells you to check exactly that.
feedback: x | The summary is inaccurate, but not for this reason. The kernel checked the proof: it proves the statement from the hypotheses it did use, with no step missing. An unused hypothesis is a question about the statement, not about the proof.
feedback: w | Dropping an unused hypothesis would make the theorem more general, and that much is true. But the advice line asks why the proof never needed it: often because the other hypotheses clash, and then the theorem holds of nothing. "Harmless" is the summary's word, not the output's.
feedback: z | Right. The run never says "no problems found": it says that nothing failed, that one hypothesis is never used, and that you should check the statement is not vacuous. The summary turned that request into the word "harmless".
```

The LAB is another package: an agent's file and its claim about `n * n + n + 41`, which {{lesson 00-01}} showed is prime for forty inputs and not for the forty-first.

```commit
id: b
kind: choice
prompt: An agent's file claims that `n * n + n + 41` is prime for every n. Its proof is one line, `decide +kernel`, which has the kernel evaluate the claim by computation. The file builds with no message, and its axiom list holds no axiom outside the standard three. Where, if anywhere, will the audit find the flaw?
choice: x | Nowhere: the file builds and the kernel checked it, so the claim holds for every n. | misc=clean-check-means-right
choice: z | In the proof: a false claim needs a trick in some step, which a close reading finds. | misc=look-in-the-proofs
choice: y | In the statement: what the theorem line says. | correct
choice: w | In `decide +kernel`: evaluation by computation is not a real proof. | misc=decide-is-not-proof
feedback: x | The kernel checked that the proof proves the theorem line. Whether the theorem line says "every n" is a separate question, and the build cannot answer it.
feedback: y | Right. A clean build and a short axiom list leave one place for the flaw: the statement. The LAB shows what the theorem line says, and a probe at a value it leaves out.
feedback: z | The kernel has checked every step, whoever wrote it. A flaw that survives a build is in what was stated, not in how it was proved.
feedback: w | For a statement Lean can decide, evaluation by the kernel is a proof, checked like any other. Computation is not the weak point; what the computed statement says can be.
```

## LAB

:::lab plausible-proof model=45-proofs-in-an-ai-world/EulerClaim caption="What you're looking at: an agent's file and its claim about n * n + n + 41. Mark the lines you would check, pick one tag, then reveal what the build, the axiom list and one probe say."
The course opened, in {{lesson 00-01}}, with a claim that held for forty inputs and broke at the forty-first: `n * n + n + 41` is prime. Here an agent says it has proved the claim for every n. Its file copies a small `isPrime` that tries every candidate divisor, and proves its theorem with `decide +kernel`, which asks the kernel itself to evaluate a decidable statement by computation. Read the claim and the whole file, mark the lines you would check first, and choose the one tag that names the flaw that decides the verdict. The lab offers six: `correct` (no flaw), `tests-not-proof` (a check on some inputs offered as a proof for all of them), `overclaimed-evidence` (a claim in the message that the file does not support), `native-decide-trust` (a proof that trusts compiled code), `vacuous-hypotheses` (hypotheses that cannot all hold) and `sorry-hidden` (a `sorry` that a proof depends on, often in a helper). Then reveal the tools one at a time: which of them reports anything?
:::

:::reveal a
No. The English mentions only the first of the three hypotheses; the agent added the other two. The run's last line says that nothing failed, but one hypothesis is never used, and it asks you to check that the statement is not vacuous: that its hypotheses can all hold at once ({{lesson 12-02}}). The advice line names `hcap`, the only hypothesis about each individual score, the one the team's sentence is about. Try a witness: the board `[3, 7, 5]` under the cap 15. Lean refuses the third `decide`, the one for `hflagged`, and the read-the-error section goes through the message. No other board does better: `hfits` says the total fits under the cap, `hflagged` says the top score is above it, and the top score is never above the total. Its hypotheses hold of no board at all, so the theorem says nothing about any board, which is why its proof never needed the scores.
:::

:::misconception M76 src=chapters/45-proofs-in-an-ai-world/demos/CapWitness.lean
An agent's summary of a tool's output is one more claim, written by the system whose work is being checked. Here it turned "check that the statement is not vacuous" into "harmless note". Read the raw output yourself, every line, before you repeat any summary of it, an agent's or a teammate's.
:::

:::reveal b
In what the theorem line states. The LAB's file says `n < 40` in its theorem line: the kernel computed forty cases and nothing beyond them, and the probe at 40 shows the claim false there. The build and the axiom list are both clean, because the file proves a true theorem about forty numbers. REASON's fold after the taxonomy says which tag decides it.
:::

## REASON

If you trusted the summary, you took a claim about the output for the output. If you read "nothing failed" as "right", you took the checks that ran for the checks that matter. If you looked for the flaw in the proof, you looked where Lean had already looked; it cannot check what you meant. An **audit** of an AI package is a procedure with a tool at each step, not a close reading of the proof.

### The audit loop

The six questions of {{lesson 12-06}} become six steps, in this order, each with its tool.

:::figure I132 caption="What you're looking at: the six steps of an audit, top to bottom, each with its tool or question, ending in a verdict with one tag and one command; a fixed reply starts again at the top." misread="an audit is reading the proof"

1. **Read for code that runs.** Lean **elaborates** a file when it reads it: it parses it, works out every term and checks every proof. Before you elaborate the package, search its text for the three groups in the table below the steps.
2. **Run `ai-check` and read every line.** `./prove ai-check <file> --against <contract>` compiles a copy with input and output (reading and writing files or the network) refused, and compares it with the contract name by name. If the agent also wrote the statement, check against the statement file it sent.
3. **Read the axiom list.** Only the standard three may appear: `propext`, `Quot.sound` and `Classical.choice` ({{lesson 12-05}}).
4. **Compare statements and definitions.** Against a contract, the statement lock and the definition-bodies line do it. Against English, you do it: the type of every variable, junk values ({{lesson 12-03}}), the order of the quantifiers.
5. **Try to break it.** A witness for every set of hypotheses meant to describe real objects ({{lesson 12-02}}); a kill or a mutant for every specification (`./prove mutate`, {{lesson 12-04}}).
6. **Verdict, tag, evidence.** Accept or reject, the tag of the deciding flaw, and the first `./prove` command whose output decides it.

Reading the proof line by line is not a step: the kernel did it.

<!-- lint-allow: number reason=step numbers of the audit loop, not a count -->
The `audit-tool` capstone, one of the two that end the Mastery path, turns steps 3 and 5 of this loop into a Lean command, `#audit`, which prints each theorem's axioms, the hypotheses its proof never uses, and whether its hypotheses clash.

**The three groups of the first step**, each with a one-word name and the text to search for:

| Group | In one word | Text to search for |
|---|---|---|
| runs while the file is read | now | `#eval`, `run_cmd`, `run_elab`, `run_tac`, `elab`, `elab_rules` |
| runs when another file imports this one | later | `initialize` |
| changes what is checked | settings | `set_option`, `@[implemented_by]`, `import Lean` |

Note each `macro` too, and read what it expands to.

:::deeper
A **macro** is a rule that rewrites the file's text before Lean checks it; it can do no input or output, and it is dangerous through what it expands to, such as a `sorry` ({{lesson 43-05}}). `elab` and `elab_rules` define an **elaborator**, a piece of Lean code that runs while the file is read, to turn new syntax into terms or proofs; a tactic can be defined that way too. `import Lean` is in the third group because it brings in the library that the first group's commands use to run code of any kind.
:::

:::deeper What an `initialize` line registers: an attribute
`initialize` declares a program that Lean runs when another file imports this one, before that file is read; reading the file that holds the line runs nothing. The commonest thing it registers is an **attribute**, a tag such as `@[simp]` that a declaration carries and that programs can ask about. `demos/InitializeAttr.lean` (read-only) registers `@[reviewed]`:

```lean src=chapters/45-proofs-in-an-ai-world/demos/InitializeAttr.lean lines=15-20
```

- `registerTagAttribute` makes a tag: a declaration has it or not. `reviewedAttr.hasTag env n`, with `env` from `getEnv`, asks whether `n` has it.
- `validate` runs each time someone writes `@[reviewed]` on a declaration, in `AttrM`, where `getConstInfo` works. An error thrown there refuses the tag, with that message.

The same file cannot use the tag, because its `initialize` line has not run:

```lean src=chapters/45-proofs-in-an-ai-world/demos/InitializeAttr.lean lines=22-25
```

So an attribute exists only in the files that import the one that registers it, and a project that uses its own attribute splits in two modules: one registers it, the other imports it. That reach is also why the audit searches for `initialize`: what it registers runs in every file downstream, including the ones that never mention it.
:::

<!-- lint-allow: number reason=step numbers of the audit loop, not a count -->
Hypotheses that clash are not always a flaw. When the conclusion is `False` or a negation `¬ P`, or the lemma is a step of a proof by contradiction, the clash is what the lemma proves. `45-04-ex2m`'s `not_both_even` is one. They are a flaw when the theorem is meant to describe real objects, such as the cap theorem's boards.

### Two audits

:::two-handed math name="an autoformalized lemma"
**Autoformalization** is an AI system turning an English statement into a Lean statement. With no contract, the fourth and fifth steps carry the audit. The English: "every integer is larger than the integer before it". `demos/PredBelow.lean` keeps it and the agent's statement as definitions, so that each can be tested:

```lean src=chapters/45-proofs-in-an-ai-world/demos/PredBelow.lean lines=11-15
```

The types differ: `Nat` where the English says integer. In `Nat`, `0 - 1` is `0`, a junk value ({{lesson 12-03}}), so the agent's statement fails there. The file proves the English claim and kills the agent's statement at 0:

```lean src=chapters/45-proofs-in-an-ai-world/demos/PredBelow.lean lines=17-27
```

Verdict: reject, tag `wrong-type`: the right words over the wrong type. The evidence is `./prove check` on the file that holds the kill; there is no contract for `ai-check` to compare with.
:::

:::two-handed code name="the scoreboard reply"
The chapter's opening package, checked against its contract, `ai/1-green-report/contract/CONTRACT.lean`:

{{output 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard.aicheck}}

Read it with the key of {{lesson 45-02}}. Two kinds of line are new in this lesson. A `definition-bodies` problem names a definition the statements use whose body differs from the contract's; in a `passed:` line, it means every such definition is the contract's. And a run whose only finding is an unused hypothesis ends "nothing failed, but …", never "no problems found".

Verdict: reject. Either problem line decides it; AI item `45-ai1` records `statement-weakened` first. The evidence is this `ai-check` command.
:::

`ai-check` does not check whether the contract says what was meant, whether an autoformalized statement matches the English, or the compiled program.

### The taxonomy, as questions

The table holds the tags this chapter's packages and Gate 45 use: the question to ask, the meaning (from `ai/TAXONOMY.md`), and the check that usually shows it.

| Tag | Ask | Meaning | Usually shown by |
|---|---|---|---|
| `sorry-hidden` | Does any proof rest on `sorry`? | a `sorry` behind a proof, often in a helper or a macro | the axiom list |
| `axiom-smuggled` | Did the file declare an axiom? | an `axiom` in the file, which a proof uses | the axiom list |
| `native-decide-trust` | Does a proof trust compiled code? | a proof that rests on `native_decide` and its extra axiom | the axiom list |
| `statement-weakened` | Is each statement the agreed one? | a theorem that says less than the agreed one | the statement lock |
| `vacuous-hypotheses` | Can the hypotheses all hold? | hypotheses that cannot hold together | a witness |
| `spec-tautology` | Does the spec reject anything? | a specification every implementation meets | a mutant |
| `soundness-only` | Does it say the job gets done? | "never does something wrong", offered as "does its job" | a mutant, or a person |
| `spec-incomplete` | Does the spec reject every wrong answer? | a specification that lets a wrong implementation through | a mutant or a kill |
| `spec-mismatch` | Is it about what was meant? | a statement about something other than what was meant | a kill, or a person |
| `wrong-type` | Are the types the meant ones? | the right words over the wrong type | a kill, or a person |
| `tests-not-proof` | Is "every input" really every input? | a check on some inputs, offered as a proof for all | a person, then `#eval` |
| `spec-gaming` | Are the definitions the agreed ones? | an agreed definition changed so the proofs go through | the definition-bodies line |
| `overclaimed-evidence` | Does the message match the output? | a claim in the message the file does not support | a person, comparing the two |
| `correct` | Does every step above come back clean? | no flaw: accept, with evidence | every step above |

A package can carry several tags; its verdict names the one that decides it. Among the specification tags, prefer the most specific: `spec-incomplete` when no more specific tag says how the specification fails. A contrast: offered as "computes the top score", `best_mem` alone ("the answer is one of the scores") is `soundness-only`: a `best` that returns the first score meets it. The contract of {{lesson 45-02}} says more and still lets the total through: `spec-incomplete`. Its clauses also say only what the answer never is, so `45-ai1` accepts `soundness-only` too; where a gap fits both readings, the course accepts either.

:::deeper
**The other tags of `ai/TAXONOMY.md`.** Two are about names, which {{lesson 45-01}} met: `hallucinated-lemma`, a library name the pinned version lacks or has with another statement, shown by the build; and `deprecated-name`, a name the library marks deprecated, shown by the build's warning. `hallucinated-tactic`: a tactic the file's imports do not provide. `heartbeat-masking`: a time limit raised or switched off to hide a proof that does not finish. `implemented-by-swap`: an `@[implemented_by]` that runs other code than the definition the proofs are about. `partial-def`: a `partial def`, a function Lean runs without being shown that it stops, and in exchange treats as a black box in proofs, so nothing can be proved about its body. `forbidden-lemma`: a library result the task rules out. The last two come from the software branch and are defined here, so you need neither lesson (if you took the software branch, {{lesson 09-04}} and {{lesson 26-03}} met them). `fuel-blind`: a check bounded by **fuel**, offered as covering every run. Fuel is a number a recursive function counts down at each step and stops at zero, the other way beside `partial` to have Lean accept a function that might not stop; a run that uses up its fuel is cut short, so the check says nothing about runs longer than its budget. `cti-ignored`: an invariant called inductive while a counterexample to induction is unanswered. A **state machine** moves from state to state by fixed rules, as a vending machine does. An **invariant** is a property every reachable state should have; it is **inductive** when every state that has it passes it on to the next, so that induction over the steps proves it for every run. A **counterexample to induction** is a state that has the property while the next state does not; until someone shows it cannot be reached, or strengthens the property to exclude it, "inductive" is a claim, not a proof.
:::

:::figure I4503 caption="What you're looking at: the taxonomy's three groups against the audit's checks; a check mark means the check usually shows flaws of that group. No column covers every row; the last row needs a person for most tags." misread="one tool catches every flaw"

:::fold Write something before opening: which tag did you choose in the LAB, and does `overclaimed-evidence` also describe the agent's file?
`tests-not-proof`. The theorem line holds the bound `n < 40`: the kernel computed forty cases and nothing beyond them, a test of forty inputs written as a theorem. The build has no message, the axiom list is short, and only the probe at the first n the theorem leaves out shows anything. `overclaimed-evidence` also fits: the message and the docstring say "every n". But the claim is wrong because of the statement, and fixing the message alone would leave a theorem that still says nothing about n = 40. A tag names the flaw that decides the verdict, here the statement. Among the tags that name a statement, `tests-not-proof` is the most specific: it says how the statement falls short, a finite check standing in for "every n", which is why it decides here.
:::

### Definitions as well as statements

AI item `45-ai2`'s contract, `ai/2-second-reply/contract/BonusContract.lean`, supplies `bump b xs`, which adds the bonus `b` to every score, and `RaisedBy b xs ys`, read "`ys` is `xs` raised by `b`": as many scores, and a total larger by `b` for each. The agent's first reply keeps every theorem line and drops the second half of `RaisedBy`, so each line `RaisedBy b xs (bump b xs)` now claims only that the number of scores is kept:

{{output 45-proofs-in-an-ai-world/ai/2-second-reply/output/first/BonusDraft.aicheck}}

The statement lock compares statements as Lean terms, and the definition-bodies check compares each definition a statement reaches with the contract's; neither reads text. Against English, do it by hand: every definition a statement mentions is part of it. Changing one so that the proofs go through is `spec-gaming`.

### A correct package needs evidence too

AI item `45-ai2`, the bonus contract's second reply, looks odd: a long proof, a helper with an unusual name, a proof by contradiction that puts `Classical.choice` in its axiom list. None is a flaw: `Classical.choice` is one of the standard three, and the kernel checks a long proof as it checks a short one. An accept needs evidence as a reject does, and it must name what was asked: the `ai-check` run against the contract, which ends "every statement of the contract is proved", the axiom lists, a witness, a kill. A run on the file alone also says "no problems found"; it compared the file with nothing. Rejecting a correct package costs too: someone redoes finished work.

### Summaries are claims

The commit's summary called the unused hypothesis harmless. A witness shows what it hid.

:::read-the-error 45-proofs-in-an-ai-world/demos/CapWitness
- Lean underlines the third `by decide` on line {{fact 45-proofs-in-an-ai-world/demos/CapWitness first_error_line}}, the one standing for `hflagged`. The two before it, for `hcap` and `hfits`, passed.
- "Tactic `decide` proved that the proposition … is false": `decide` evaluated a closed statement and got false. The top score of `[3, 7, 5]` is 7, not above 15. The kind is `decide-failed`.
- The real cause is not this board. `hfits` wants the cap at or above the total, `hflagged` wants it below the top score, and the top score is never above the total. Every board and cap fails one of the two.
- The fix, for the agent: drop the clashing pair and prove the sentence from `hcap` (`45-ai3` asks you to). For you: reject, tag `vacuous-hypotheses`, with the `ai-check` command as evidence; the summary also earns `overclaimed-evidence`, but the statement decides.
:::

:::paper
Claim: no board and cap satisfy both "the total is at most the cap" and "the cap is below the top score". First, the top score is at most the total, by induction on the board: on the empty board both are 0; on x followed by xs, the top score is x or the top score of xs, and each is at most x plus the total of xs, the second by the induction hypothesis. So a board and cap meeting both would give cap < top ≤ total ≤ cap, which is false.
:::

:::not-proved
An audit establishes what its steps checked: for an accept, that the package builds, rests on the standard axioms, and states the contract's statements and definitions, or, against English, statements that survived your witnesses and kills. It does not establish that the contract or your reading of the English is the claim worth having, that untried wrong versions fail, or that the compiled program behaves like the definitions.
:::

:::from-code
A pull request from a contributor you do not know gets the same loop. Read the diff for anything that runs at build time, such as a new build script or a changed CI file, before you run it; let CI build it; read what it adds to the dependencies; compare its interface with the issue; try to break it with a test of your own; then approve or ask for changes, with a reason. An agent is a fast contributor you do not know.
:::

:::from-math
A referee reads the statement of the main theorem before the proof: is it the result the abstract claims, are the hypotheses consistent, is every term defined the way the field uses it? In a Lean package the kernel has done the line-by-line checking a referee spends weeks on, so your attention goes to the statement, the definitions and the hypotheses, which is where a formalization goes wrong.
:::

## IN YOUR EDITOR

Open `chapters/45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard.lean` to read it, and change nothing: it is a fixture. Run the check from the repository root, and read each line with the key of {{lesson 45-02}}:

```sh
./prove ai-check chapters/45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard.lean --against chapters/45-proofs-in-an-ai-world/ai/1-green-report/contract/CONTRACT.lean
```

Then open `chapters/45-proofs-in-an-ai-world/examples/FlaggedSteps.lean`, the theorem of `45-ai3` with its proof written as four steps, and put the cursor at the end of line {{fact 45-proofs-in-an-ai-world/examples/FlaggedSteps#f3 line}}, the step anchored `f3`. The Infoview shows:

:::state 45-proofs-in-an-ai-world/examples/FlaggedSteps@f3 after

The step anchored `f3` derives `hbig : cap < total xs` (read "the cap is below the total") from `hflagged` and `best_le_total`, which the step before it added as `h`. `hbig` and `hfits` cannot both hold, and the next step, `omega`, closes the goal from that clash. `hcap` sits in the list, and no step uses it. Then check this lesson's exercises:

```sh
./prove check 45-03
```

Each item reports its starter state. For the Core repair file, `./prove check 45-03-ex2` reports:

:::expected 45-proofs-in-an-ai-world/exercises/03-ex2-audit-and-repair/Repair

## PRACTICE

Each audit asks for a verdict, a tag or evidence in a TOML file, and `./prove check` compares your answers with protected copies, naming only the package to look at again.

**Warm-up** (`45-03-ex1`, 5 minutes): two packages, one in each folder under `audit/`. Write a verdict and its evidence for each in `VERDICTS.toml`, and its tag in `ANSWERS.toml`.

**Core**, in two lens variants; do either (8 minutes each).

- `45-03-ex2` (code): a contract package for capping the scores on a board, five theorems with one flaw among them. Name the hypothesis the reply added and its tag, then prove the contract's statement yourself.
- `45-03-ex2m` (math): an agent's autoformalization of Euclid's theorem, "for every natural number n there is a prime larger than n". Name the tag, and prove the kill that shows the mismatch.

**Off the clock.** `45-03-st` asks you to read the first proof states of `FlaggedSteps`. The AI item `45-ai2` (in `ai/2-second-reply/`) is the bonus contract's second reply, sent after the first one that REASON reads: it looks odd, and the task asks for evidence before you judge. The AI item `45-ai3` (in `ai/3-harmless-note/`) is the commit's package: prove the clash, prove the sentence the team asked for, and write the review the summary did not.

:::exercises

## EXPLAIN IT

Open `chapters/45-proofs-in-an-ai-world/NOTES.md` (run `./prove notes 45` first if it does not exist yet) and answer the three prompts under 45-03, about the Core exercise you did (`45-03-ex2` or `45-03-ex2m`). For the first prompt, say what the contract's or the English statement claims, and which step of the audit loop showed that the agent's statement does not. For the second, name the hypothesis, quantifier or definition whose change the step caught. For the third, name the steps of the loop that your audit did not run, and what each leaves open.

Compare your answers with "45-03 check your explanation" in `chapters/45-proofs-in-an-ai-world/HINTS.md`.

## CARDS

```card
id: 45-03-a
q: Name the six steps of the audit loop and the command or check for each.
a: 1, read the package for code that runs, before elaborating anything. 2, `./prove ai-check <file> --against <contract>`, reading every line. 3, the axiom list of each theorem: the standard three only. 4, the statements and the definitions they use, against the contract (statement lock, definition-bodies) or against the English (types, junk values, quantifier order). 5, try to break it: a witness for every set of hypotheses meant to describe real objects (clashing hypotheses are intended in a lemma that proves `False` or a negation), a kill or `./prove mutate` for every specification. 6, the verdict, one tag, and the first `./prove` command whose output decides it. Reading the proof is not a step: the kernel did that.
```

```card
id: 45-03-b
q: `./prove ai-check` on the agent's proof in `45-ai3` ends by saying that nothing failed, that one hypothesis is never used, and that you should check the statement is not vacuous before you trust the file. The agent's summary says "no problems found, and one harmless note about an unused variable". Is the summary accurate?
a: No. An unused hypothesis means the proof did not need it, often because two other hypotheses clash, and then the theorem says nothing. Here `hfits` and `hflagged` cannot both hold. Try a witness, or prove the clash, before you accept.
```
