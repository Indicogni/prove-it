---
id: 00-05
title: Your workbench and how this course works
minutes: 29
track: essentials
branch: spine
lane: none
for_paths: []
experimental: false
explain: program
introduces: []
constructs: []
requires: []
lens: both
lab: proof-theater
lab_model: 00-the-claim-that-held/demos/ClampGuarded
figures: [I0001, I38, I39, I169]
recall: [00-04-a, 00-03-b, 00-02-a]
skills: [evidence]
milestone: 0
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

## RECALL

Three cards come back: what "Lean accepted it" checks and what stays your job ({{lesson 00-04}}), why one proof of the swap covers every p and q ({{lesson 00-03}}), and what to do with the inputs a failed proof describes ({{lesson 00-02}}). Answer each one in your head before you reveal it, then rate yourself: got it, partly, or missed. Your rating decides when the card comes back.

## COMMIT

So far everything ran in your browser. This lesson moves you to your own workbench: Lean on a machine you control, an editor, and the course's checking command. Two predictions first. Both are about material from outside the course: a proof you found on the web, and proofs of your own.

Chapter 00's predictions never count toward your calibration, the record of how often your confidence matched your results. Commit anyway: only a guess you wrote down can surprise you.

```commit
id: a
kind: choice
prompt: An old web page shows a proof of the swap from {{lesson 00-03}}, written for Lean 3, an earlier version of Lean. You paste it into a course file. What happens?
choice: y | It works: a proof that Lean accepted once stays correct in every later version. | misc=M13
choice: z | It works, and Lean prints a warning that the syntax is out of date. | misc=old-syntax-warns
choice: x | Lean rejects it, and the messages complain about words like begin, not about versions. | correct
choice: w | Lean rejects it with a message saying the proof is for an older version. | misc=error-names-version
feedback: x | Right. A Lean proof is text written for one version of Lean, and keywords, commands and library names change between versions. The LAB shows what Lean prints for this exact snippet.
feedback: y | The mathematics does not change, but the text of a proof is instructions to one version of Lean. When a keyword or a library name changes, the same text no longer reads as a proof at all.
feedback: z | Lean 4 has no rules for Lean 3 syntax, so it reads old text as Lean 4: an error, not a warning, and the messages are about words it could not use. Names renamed within Lean 4 are different: they often still work for a while, with a warning that they are deprecated.
feedback: w | It is rejected, but no message names an older version. Lean reads the file as the version it is, and complains about the words it cannot use. Recognising the old style is your job.
```

```commit
id: b
kind: choice
prompt: You want to keep your own proofs, from your work or your coursework, next to the course files, in a copy of the course stored online. Which copy should hold them?
choice: y | A copy anyone can read, so others can follow your progress. | misc=public-fork-ok
choice: x | A copy that only you, and people you choose, can read. | correct
choice: z | A folder inside the dev container, the course's ready-made Linux setup: it keeps them private. | misc=container-isolates
feedback: x | Right. Proofs about your employer's code or about results you have not published should be readable only by the people you choose. The last section of REASON has the steps.
feedback: y | Anyone could then read every file in it, including proofs about your employer's code or results you have not published. Work you want to show can go public later, on purpose.
feedback: z | The dev container decides where code runs, not who can read your files. Anyone who can read the copy you send your files to can read your proofs, wherever you wrote them.
```

## LAB

Open the old snippet in the Lean playground, with nothing installed. `demos/Lean3Snippet.lean` holds the swap you read in {{lesson 00-03}}, written the way proofs were written for Lean 3, the version before Lean 4:

{{live 00-the-claim-that-held/demos/Lean3Snippet}}

Here is everything the course's checker printed for it, on the course's own Lean version:

:::expected 00-the-claim-that-held/demos/Lean3Snippet

:::reveal a
Lean rejected it. Lean 4 reads the snippet as Lean 4 and reports {{fact 00-the-claim-that-held/demos/Lean3Snippet errors}} errors; it takes `begin` for an unknown name. None of the messages mentions Lean 3. Many old web pages still use that style, and so do some answers from AI assistants that learned from those pages. REASON reads the messages one at a time.
:::

:::reveal b
In a copy that only you and people you choose can read. On GitHub that is a private repository; a public fork is readable by anyone. The dev container does not change that: it decides where code runs, not who can read what you push. The last section of REASON gives the steps, and says what the container does and does not isolate.
:::

## REASON

:::misconception M13 src=chapters/00-the-claim-that-held/demos/Lean3Snippet.lean
If you picked "it works", you treated a proof as timeless. The mathematics is; the text is not. A Lean proof is written in one version's syntax, against one version's library, and both change. Old snippets, and AI answers learned from them, fail often, and the error rarely says why. Before you paste, ask which version a snippet was written for. When Lean rejects one, suspect the version before you suspect yourself.
:::

### Words for this lesson

| Word | Meaning |
|---|---|
| terminal | the window where you type commands |
| repository | the course's folder of files, kept with git, a tool that records every change; its top folder, the one that holds `START.md`, is the **repository root** |
| push | send your recorded changes from your machine to the copy stored online |
| fork | a copy of someone's repository under your account; a fork of a public repository is public |
| private repository | a repository only you, and people you invite, can read |
| container | a self-contained Linux system that Docker builds from a recipe in the repository; the **dev container** is the course's |
| extension | an add-on for VS Code, such as the Lean 4 extension |
| gate | the graded test that ends a chapter |

### Set up, one of three ways

From chapter 01 on you write Lean, so you need a workbench: Lean, pinned to one exact build; an editor that shows Lean's view of your file as you type; and `./prove`, the course's command that checks your work.

| Way | What you need | Choose it when | The wait |
|---|---|---|---|
| GitHub Codespaces | a GitHub account and a browser | you want nothing installed | minutes, while the container builds; the engine comes built |
| The dev container | Git, Docker, and VS Code with its Dev Containers extension | you want the same setup on your own machine | minutes, while the container builds; the engine comes built |
| A local install | Git or a ZIP of the course, and a terminal | you also want Lean for your own projects | the downloads, then minutes while the first `./prove` command builds the engine |

Codespaces runs the dev container on a GitHub machine, in your browser; the waits are outside the lesson's minutes. [START.md](../../../START.md) has the steps. Locally, first get the course and open a terminal at its root ([Your computer](/learn/prove-it/computer/) explains terminals, files and folders):

:::figure I0001 caption="What you're looking at: a new terminal in the home folder, where START.md is not found; after cd prove-it the same command finds it, on macOS and in Windows PowerShell." misread="the course's commands work from any folder"

:::deeper Get the course and open a terminal, one move at a time
1. **Open a terminal.** Windows: press Start, type PowerShell, and open **Windows PowerShell**. macOS: open **Terminal**. A new terminal starts in your home folder.
2. **Get the course.** With Git: install it first if you need to (Windows: Git for Windows, from git-scm.com; macOS: run `xcode-select --install` and accept the prompt; Linux: your package manager), then run `git clone https://github.com/Indicogni/prove-it.git`, which makes the folder `prove-it`. Without Git: on the course's GitHub page choose **Code > Download ZIP**, unzip it, rename the folder to `prove-it`, and move it into your home folder (`%USERPROFILE%\prove-it` on Windows, `~/prove-it` on macOS and Linux).
3. **Go into the course folder:** `cd prove-it`.
4. **Check where you are:** `dir START.md` on Windows, `ls START.md` on macOS and Linux. When it prints the file's name, you are at the repository root. In each new terminal, `cd prove-it` first.

On Windows, PowerShell refuses to run a downloaded script by default ("running scripts is disabled on this system"), so START.md runs the installer as `powershell -ExecutionPolicy Bypass -File scripts\get-tools.ps1`, and you type `.\prove.cmd` wherever this course writes `./prove`. START.md also says how to put Lean on your `PATH`, the list of folders a terminal searches for commands, and what to do when a step fails.
:::

:::deeper Disk and memory, measured on the course's pinned versions
| Part | Disk | Memory | When |
|---|---|---|---|
| Core: the Lean toolchain, the engine and the chapters | about 4 GB | under 1 GB for one check | from chapter 01 |
| Mathlib, the mathematics library | about 7.4 GB more, from a download of about 0.5 GB | about 7.4 GB at the peak of one check | from chapter 30 |
:::

### Check the workbench

Every way ends at the same command, at the repository root (Windows, local install: type `.\prove.cmd` wherever this course writes `./prove`):

```sh
./prove doctor
```

It prints one line per check (the Lean build, Mathlib, disk space, a tiny Lean file, the sandboxed check, your editor) and a last line that says the workbench is ready. Fix any problem first; `START.md` lists the usual ones. Two lines are expected before chapter 30: Mathlib's cache is not downloaded, and "sandbox available: no", which is normal on macOS, Windows, Codespaces and the dev container; CI gives the sandboxed verdict. A sandbox is defined at the end of REASON.

Then run your first check:

```sh
./prove check 00-05-ex1
```

It reports the *starter state*: the file is as shipped, and its gap, the part that is yours to fill, is still open. PRACTICE fills it.

Most exercises also lock the statement you must prove. `./prove check` compares each locked statement, symbol by symbol, with a protected copy, so editing a statement fails the check even when the proof builds. This is the course's **statement lock**.

### The editor workbench card

The course uses VS Code with the official Lean 4 extension. Three moves cover chapter 01; the [reference page](/learn/prove-it/reference/#workbench) has the full card.

:::deeper The three moves
| What | How | When you need it |
|---|---|---|
| The Infoview | the panel beside every `.lean` file; from the command palette (Ctrl+Shift+P, or Cmd+Shift+P on a Mac), **Lean 4: InfoView: Toggle InfoView** | always: the state, messages and `#eval` results at the cursor |
| Hover | rest the mouse on a name | what a name is, and the statement Lean built |
| **Lean 4: Server: Restart File** | from the command palette | a note at the top of a file says its imports are out of date |
:::

Whatever the editor shows, verdicts come from `./prove`.

### How this course works

| Part | In one line |
|---|---|
| The loop | RECALL, COMMIT (predict, say how sure you are), LAB, REASON, IN YOUR EDITOR, PRACTICE, EXPLAIN IT |
| Calibration | the [progress page](/learn/prove-it/progress/) compares your confidence with your results; it never grades you |
| Hints | four per exercise; opening hint 3 or 4 marks the item "passed with help", on your machine only |
| Cards | two per lesson join your review queue and come back after 1, 3, 7, then 21 days |
| Paths | `./prove path` shows or switches your path; `./prove next` names your next lesson |
| Lenses | Code, Math or Both: which examples come first, and which side notes open |

A *path* is the list of lessons you take. Every path starts in the same spine, chapters 00 to 12, and the paths branch after it. The Core paths take the whole spine. **Essentials**, the shortest complete route, and **Mathematics express** take a selection of its lessons. On the Math lens, two lessons for people who already write proofs, 01-00 and 02-00, can replace the first lessons of chapters 01 and 02: the *math fast lane*.

:::figure I38 caption="What you're looking at: every lesson of the course, grouped by part, with the Essentials lessons marked; the filter shows one path at a time." misread="the order is fixed for everyone"

:::figure I39 caption="What you're looking at: the spine, which every path starts in, whole or as a selection of its lessons; the two branches after it; and Mastery after a branch." misread="the branches are separate courses"

`CONCEPTS.md` explains each part, and the [path pages](/learn/prove-it/paths/) list every lesson.

:::from-code What each spine chapter buys a programmer
The same lines are on the [Software path page](/learn/prove-it/paths/software/).

<!-- lint-allow: number reason=chapter numbers in the table, not counts -->
| Chapter | What you can do after it |
|---|---|
| 01 | write values, types and functions, and tests as `#guard` lines and `example … := rfl` that every build checks |
| 02 | design data so that a meaningless state cannot be written, with failure and state as ordinary values |
| 03 | tell what a build accepted: a statement as a type, the cost of `sorry`, the axiom list |
| 04 | read a proof state and an error; write an authorization policy's rules as hypotheses |
| 05 | prove requirements built from "and", "or", "not" and "if and only if", such as an edit policy |
| 06 | state "for every request" and "for some user" claims, and catch a swapped order in a contract |
| 07 | prove an optimiser's rewrite rules sound: both sides evaluate to the same value on every expression |
| 08 | prove a loop with an accumulator equal to its specification, by induction |
| 09 | keep a specification apart from its implementation, and run a sort proved to return sorted output as an executable |
| 10 | read what `simp`, `decide`, `omega` and `grind` closed, and what their reports mean |
| 11 | triage a stuck proof, often the first sign that the code or the claim is wrong |
| 12 | audit a teammate's or an assistant's pull request: statement, vacuity, junk values, mutants, axioms |
:::

:::from-math What each spine chapter buys a mathematician
The spine teaches the language before the mathematics library of chapter 30, so its examples are small. What each chapter lets you do with a proof:

<!-- lint-allow: number reason=chapter numbers in the table, not counts -->
| Chapter | What you can do after it |
|---|---|
| 01 | compute with definitions and check one instance by evaluation, as with the closed form for 1 + 2 + … + n |
| 02 | define your own objects, such as fractions, Gaussian integers and Peano's naturals, and see why a structure is a product and an inductive type is freely generated |
| 03 | tell a statement from a yes-or-no check that computes it, `Prop` from `Bool`, and read a proof as a certificate that the kernel re-checks |
| 04 | read a proof state, what you know and what remains to show, as the running margin of a paper proof |
| 05 | use the rules of natural deduction for "and", "or", "not", "implies" and "if and only if", vacuous truth, and proof by contradiction |
| 06 | state ε-δ claims with the quantifiers in the right order (continuity and uniform continuity differ only in that order), and negate them correctly |
| 07 | rewrite with proved equations and write a chain of equalities as a calculation |
| 08 | prove by induction on numbers, lists and trees, strengthen a hypothesis that is too weak, and use strong induction |
| 09 | separate a definition from a fast way to compute it, and prove that recursion terminates |
| 10 | know what an automatic step such as `simp` or `omega` decided, and which part of the argument it hid |
| 11 | get unstuck: look for a counterexample first, find the lemma you need, and strengthen the statement |
| 12 | check that a statement says what you meant: hypotheses that can never hold (vacuity), and junk values such as division by zero giving 0 |
:::

### Versions matter

The course pins Lean {{version lean}}: the file `lean-toolchain` names it, and `./prove` and your editor both read it. Every goal, message and number on these pages came from that version. Material from elsewhere may fail, as commit a showed, and the playground runs its own Lean, so its messages may differ. When the two disagree, `./prove` decides.

:::read-the-error 00-the-claim-that-held/demos/Lean3Snippet
- Lean underlines `begin` on line {{fact 00-the-claim-that-held/demos/Lean3Snippet first_error_line}}, the first word of the proof. It calls it an `Unknown identifier`: Lean 4 has no keyword `begin`, so it reads the word as the name of something, and nothing in the file has that name. The course's label, parse-error, names the parse error that follows, at the first comma; the first message is this one.
- Nothing in the output says "this is Lean 3". Lean 4 has no rules for Lean 3 syntax, so it reads every file as Lean 4.
- Next, the first comma is an `unexpected token`: Lean 3 ended each step with a comma, and Lean 4 does not. Last, the bare `end` is refused: this file opens `namespace Lean3Snippet`, so Lean 4 wants that name after `end`.
- Do not repair the snippet word by word: use material written for Lean {{version lean}}. The Lean 4 form of this proof is the one in {{lesson 00-03}}.
:::

:::lean src=chapters/00-the-claim-that-held/demos/RenamedName.lean
Inside Lean 4, change is gentler: a renamed library name often keeps working for a while, with a warning that it is deprecated and the new name to use. A later release removes it.
:::

:::deeper
Why does `./prove doctor` compare a commit and not the version number? A version number is a label, and two builds can carry the same label. The commit identifies the exact source the toolchain was built from. `tools.lock` records it, together with a SHA-256 checksum of the toolchain download, so `scripts/get-tools.sh` can refuse a download that was damaged or replaced, and `./prove doctor` can confirm that the Lean you run is the one every page was generated with.
:::

### AI in this course

You may use AI assistants for explanations and for Warm-up and Core practice, but not for gate proofs or statements, checkpoints or mastery drills: the graded tests that end chapters and parts of the course. No exercise needs an API key, an account or a network call; every "AI output" here, such as the item `00-ai1`, is a committed file.

:::fold Write something before opening: a classmate says assistants may write gate statements, because Lean checks the proofs anyway. What is wrong with that?
Lean checks that a proof proves the statement as written ({{lesson 00-04}}). It never checks that the statement says what the task meant. That part is yours, and it is what a gate measures. If an assistant writes the statements, a green check says the assistant's statement has a proof. It says nothing about whether you can state a claim precisely, which is the skill the course is for.
:::

The checklist:

1. Read every change before you run code an assistant wrote. When Lean reads a file, it runs code in it: macros (code that rewrites code) and `#eval` lines run while Lean reads the file.
2. An assistant that makes checks pass by editing the checks has failed the task.
3. An AI summary of Lean's output is a claim; check it against the raw output.
4. A proof is only as good as its statement: compare the statement with the one you meant, and run `./prove axioms` to list the basic principles the proof relied on.
5. Do not paste proprietary code, unpublished research, customer data or credentials into a third-party AI tool without your organization's approval; for sensitive work, prefer a model on hardware you control.

### Your own work, and what the container does not isolate

From {{lesson 01-05}} on, milestones ask you to prove something from your own work or coursework. Keep all of it private, never in a public fork (a fork of a public repository is public); the table below says where each part is saved.

:::deeper Where each part of your work is saved
| What | Where it lives | How it is saved |
|---|---|---|
| Exercise, gate and checkpoint files you edit | the course folder | commit and push them to your private copy of the course, made on GitHub with **Use this template** (or, without that button, by pushing a clone to a new empty private repository) |
| Your own theorems | `my-proofs/`, made by `./prove my-proofs init` | gitignored, so never committed to the course copy; back them up with `./prove my-proofs export` into a private repository of their own |
| Your EXPLAIN IT notes | `NOTES.md` in each chapter folder | gitignored; copy them into `my-proofs/notes/` before you export |
| Your progress and logs | `.prove-out/` and your browser | not saved anywhere else |

A codespace keeps your edits only until you push them, and one left unused is deleted after a while.
:::

A **sandbox** is a walled-off place where code you do not trust cannot reach your files, your network or your passwords. `./prove check --sandbox` runs a check in one, but only on a local install on Linux (`START.md`). The dev container is not a sandbox. Open code you did not write there or in a codespace, after reading it, away from your other files, and know what the container does not isolate:

- the network: code inside can reach the internet;
- the repository, including `.git/`, which it shares with your machine: code can change any file, and a planted git hook (a script git runs by itself) would run at your next commit;
- credentials forwarded into it: VS Code passes in your git credentials by default, and a codespace holds a GitHub token.

:::figure I169 caption="What you're looking at: a Lean file you did not write, running inside the dev container; it reaches the network outside, and the repository and credentials the container shares; only your other files stay out of reach." misread="the dev container is a sandbox for untrusted code"

So run code you do not trust in a throwaway copy, and check `git status` afterwards.

:::not-proved
A ready workbench is a fact about your setup, not about any proof: `./prove doctor` confirms the pinned Lean build and one tiny file. A green `./prove check` on the guarded clamp proof, in IN YOUR EDITOR, is the verdict this page shows, from the same version. It covers what {{lesson 00-04}} said: the statement as written, using the basic principles its output lists ({{fact 00-the-claim-that-held/demos/ClampGuarded axioms}}). Whether `clamp_le_hi` is the claim you wanted is still yours to judge.
:::

## IN YOUR EDITOR

With your workbench set up, step through the `clamp` proof from {{lesson 00-02}} that went through once the assumption `h : lo ≤ hi` was added, then compare it with your own run.

:::lab proof-theater model=00-the-claim-that-held/demos/ClampGuarded caption="What you're looking at: the guarded clamp proof from lesson 00-02, one step at a time; open your own run of the same file to compare it with this page."
Step through it with Predict mode on. Then run `./prove goals chapters/00-the-claim-that-held/demos/ClampGuarded.lean --json` from the repository root. It writes the file `.prove-out/proof-states.json`. Open that file with "Open your own proof" under the theater: your machine's states should match this page step for step, because both come from the same version of Lean.
:::

Now open `chapters/00-the-claim-that-held/demos/ClampGuarded.lean` and put the cursor at the end of the first `split` line (line {{fact 00-the-claim-that-held/demos/ClampGuarded#s2 line}}). The Infoview shows the same state as the theater after that step:

:::state 00-the-claim-that-held/demos/ClampGuarded@s2 after

Move the cursor up to the `unfold clamp` line and back: the goal list grows from {{fact 00-the-claim-that-held/demos/ClampGuarded#s1 goals_after}} to {{fact 00-the-claim-that-held/demos/ClampGuarded#s2 goals_after}}. Then check the file from the repository root:

```sh
./prove check chapters/00-the-claim-that-held/demos/ClampGuarded.lean
```

You should see:

:::expected 00-the-claim-that-held/demos/ClampGuarded

The last line lists the basic principles the proof relied on; {{lesson 00-04}} says more. Until your workbench is ready, the same file opens in the Lean playground: {{live 00-the-claim-that-held/demos/ClampGuarded}}

## PRACTICE

**Warm-up** (`00-05-ex1`): your first file in the editor. `Workbench.lean` supplies `isPrime` and `euler` from {{lesson 00-01}}, and one `#eval` line that asks Lean to compute a number. Open the file with the Infoview visible, put the cursor at the end of the `#eval` line, read the number, and type it into the gap. Then run `./prove check 00-05-ex1`. You write no proof. In the browser: {{live 00-the-claim-that-held/exercises/05-ex1-your-workbench/Workbench}}

:::exercises

## EXPLAIN IT

Answer the three EXPLAIN IT prompts about the `#eval` line in `Workbench.lean`, under 00-05 in your notes. Run `./prove notes 00` once: it writes `chapters/00-the-claim-that-held/NOTES.md`, with a section for each lesson of this chapter, and never overwrites your answers after that. Copy the answers you wrote for 00-01 to 00-04 under their own headings.

Then open "Check your explanation" below; it is also "00-05 check your explanation" in `chapters/00-the-claim-that-held/HINTS.md`.

## CARDS

```card
id: 00-05-a
q: Which command checks that your Lean setup matches the course, and how do you know it is happy?
a: `./prove doctor`; its last line says the workbench is ready.
```

```card
id: 00-05-b
q: Where should your own proofs live, and why not in a public fork?
a: In a private repository; a public fork publishes everything in it.
```
