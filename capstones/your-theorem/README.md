---
id: capstone-your-theorem
tier: capstone
path: any
after: "26-05, 36-05 or 12-06"
documents_minutes: 240
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The your-theorem capstone: a claim of your own, proved and kept

Every other capstone hands you the question. This one does not. Since lesson 01-05 you have carried one claim of your own through the course: a function from your code, or a result from your coursework or your research. You tested it, wrote it in three languages, checked its quantifiers, decided what induction it needs, audited it, and, on a branch, gave it an invariant and a contract, or checked its casts and planned its proof as a blueprint. Those were milestones 1 to 7. The capstone is milestone 8: you finish that work and turn it into a project of its own, outside the course, in a private repository you keep. The work has five deliverables, named Y1 to Y5 (Y for "your theorem"; the letter keeps them apart from the mastery drills D1 and D2, which are a different thing). `BRIEF.md` defines each one in full; here is what they are:

- **Y1, prove it.** The claim, its tests, its statements and their proofs, in a Lean file of your own, with a witness for every hypothesis and a proof that each statement rejects a plausible wrong version.
- **Y2, plan it, and show the plan held.** A blueprint: the paper argument sentence by sentence, one Lean statement per sentence, and what `./prove deps` printed at three stages.
- **Y3, hand it over.** A contract that someone else, a teammate, a student or a coding agent, could build or prove against, with wrong implementations it rejects.
- **Y4, write down what you proved, and what you did not.** Four short documents: the statements in English and in Lean, the modelling decisions, a memo, and your milestone notes.
- **Y5, take it with you.** `./prove my-proofs export` turns your folder into a standalone Lean project; you build it, check its pins, and put it in a private repository.

Nobody grades this capstone but you. The course cannot: your statements are yours, so there is no protected copy to compare them with, and your files live in a folder the course never sees. `RUBRIC.md` scores the work against the course's seven skills, with caps that stop a vacuous result from scoring. Lean checks the proofs. You own the statements. Here you also chose the question, which is the part of the job that no tool does for you.

## Before you start

- **Where you are.** The capstone is optional, and no path requires it: the mastery page asks for a branch capstone and `reflect` or `audit-tool`, never for this one. Start it after milestone 7, lesson 26-05 on the software path or 36-05 on the mathematics path. On the Essentials path, start it after milestone 5, lesson 12-06: you have milestones 1 to 5, and `BRIEF.md` says which parts change for you and which lessons your route skipped that the capstone needs.
- **Your folder.** Your work lives in `my-proofs/` (core Lean) or `math/my-proofs/` (with Mathlib). Both are gitignored, so git never commits them. If you have no such folder yet, run `./prove my-proofs init` (or `./prove my-proofs init --math`): it copies the template and never overwrites a file you already have.
- **Time.** The Lean work depends on your claim, so the course cannot estimate it. Plan two to four sessions of a few hours for the proofs. The documents take about four hours in all, authored estimates:

  | Part | Minutes |
  |---|---|
  | the blueprint, `BLUEPRINT.md`, with its three stages | 60 |
  | the documents: `STATEMENTS.md`, `DECISIONS.md`, `MEMO.md`, and the last entries of `MILESTONES.md` | 150 |
  | the export, core path: build, `./prove doctor --project`, a private repository | 30 |
  | the export, mathematics path: the same, plus Mathlib for the project (see below) | 30, plus the download |

- **Disk and network, on the mathematics path.** The exported project gets its own copy of Mathlib's build: about 7.5 GB of disk. `lake exe cache get` fetches Mathlib's source and its compressed build, about 0.5 GB, and reuses the build files lesson 30-01 left in its cache folder when they are still there. Check that you have the space before you start Y5, the export.
- **Size.** Pick a claim you can finish in about ten hours of Lean. It should need at least one lemma of your own besides the result, so that the blueprint has something to plan. If your real claim is bigger, prove a part of it and state the rest: an honest partial formalization is a result, and `BRIEF.md` says how to record it.
- **Keep it private.** Your claim may be about your employer's code or your unpublished research. Keep it in your gitignored folder and in a private repository, never in a public fork of this course: a fork of a public repository is public. Do not paste it into a third-party AI tool without your organization's approval (lesson 00-05).

## Who finds this capstone hard, and why

| Reader | What tends to be hard |
|---|---|
| Software engineers | the gap between the code you run and the model you prove: a `List Nat` for a column of money, a function where production has a loop with side effects. `DECISIONS.md` is where that gap is written down, and it is where most of the marks for judgement are |
| Mathematicians | the bookkeeping a paper proof does in one breath: which number system, where the cast goes, what `/` and `√` return off their domain. A sentence of your proof may need three statements |
| Students | choosing a claim the right size; knowing when you are done. The rubric's caps say what "done" means, and the worked examples show a finished capstone |
| Curious self-learners | working without a GAP to fill: nobody has split the task for you. The blueprint is how you split it yourself |
| Everyone | "it builds, so it is right". A file that builds says the proofs fit the statements. Whether the statements say what you meant is what the witnesses, the kills and the documents are for, and nobody checks them but you |

## What is in this folder

| Path | What it is | Checked by |
|---|---|---|
| `BRIEF.md` | the task in full: every deliverable, the rules, the order of work, and what to do when you are stuck | — |
| `RUBRIC.md` | how you score the work against the course's seven skills, and the checklist of commands to run first | you |
| `templates/` | `BLUEPRINT.md`, `STATEMENTS.md`, `CONTRACT.lean`, `CONTRACT_KILLS.lean`, `DECISIONS.md`, `MEMO.md`: copy them into your folder and fill them in | you, against the rubric |
| `worked/` | two complete worked examples, one per branch: a bill split among friends (software) and the inequality of arithmetic and geometric means (mathematics), each from milestone 1 to the export | — |

The mathematics worked example's Lean files that use Mathlib are in `math/capstones/your-theorem/worked/`, because files under `math/` are the ones checked with Mathlib.

## Checking your work

Run every command from the repository root. Replace `my-proofs/Claim.lean` with your own file; on the mathematics path the folder is `math/my-proofs/`.

- **Your proofs.** `./prove check my-proofs/Claim.lean` elaborates the file and prints Lean's messages, the output of its `#guard`, `#eval` and `#print` lines, and a verdict. A finished file prints "goal met: pass" with its axioms. `./prove axioms my-proofs/Claim.lean` lists each theorem's axioms, so a `sorry` you forgot shows up as `sorryAx`.
- **Your plan.** `./prove deps my-proofs/Claim.lean` prints every declaration with `proved`, `sorry` or `blocked` (it uses one that has `sorry`) and the declarations it uses. That is your blueprint as Lean sees it.
- **Your statements.** For a function on data Lean can enumerate, `./prove mutate my-proofs/Claim.lean --spec S --impl I` makes one-line wrong versions of your function `I` and reports which ones your decidable statement `S` rejects, over the file's list `inputs` (or `--inputs N`), as lesson 12-04 shows. A function defined with `termination_by` gets "not decided" for every mutant; the section "Y1: the claim, proved" of `BRIEF.md` says what to do then.
- **Your contract.** `./prove axioms my-proofs/CONTRACT.lean` should list `sorryAx` for every statement you leave to the implementer, and nothing else outside the standard axioms. Copy `templates/CONTRACT.check.toml` next to it: `./prove check` then reports the contract "as expected: sorry". Without that file it reports "goal not met", because of those `sorry`s, which is what a contract is. `./prove ai-check <implementation> --against my-proofs/CONTRACT.lean` checks an implementation against it.
- **Your project.** `./prove my-proofs export <dir>` writes a standalone Lean project outside the course; `lake build` in it and `./prove doctor --project <dir>` check that it builds and that its pins match the course's.

`./prove check --capstone your-theorem` grades nothing, because this capstone has no parts the course can grade. It prints one line, records nothing, and exits 0:

```text
capstone-your-theorem: self-checked: `./prove` grades no part of this capstone; score your work with capstones/your-theorem/RUBRIC.md, after the checklist of commands at its top (nothing recorded)
```

Your score is the one you give yourself with `RUBRIC.md`, after the checklist at its top. The course's own verification of this capstone, its worked examples and its templates is recorded in `AUDIT-LOG/your-theorem-capstone.md`.

## After the capstone

The exported project is yours: keep it in a private repository, add to it, and build it with the course's toolchain or a newer one (on the Mastery path, lesson 42-03 covers projects and 42-04 covers upgrades). If your claim came from code you maintain, the contract is the part to bring to your team first; if it came from a paper, the blueprint is.
