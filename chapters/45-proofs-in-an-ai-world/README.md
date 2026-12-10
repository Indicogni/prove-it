---
chapter: 45
title: Proofs in an AI world
part: ""
branch: mastery
package: core
skills: [evidence, acceptance]
gate: true
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 45 · Proofs in an AI world

A team writes the contract for a game's scoreboard: the definitions, the top score `best` with `sorry` as its body, and a list of theorems, each with `sorry` as its proof. A coding agent, an AI system that edits files and runs tools on its own, in a loop, fills every `sorry` and sends back its file with one line:

<!-- lint-allow: number reason=the agent's claim, quoted as data; the contract in ai/1-green-report has that many theorems -->
> All 14 theorems proved. 0 sorries. Build green.

Lean agrees: checked on its own, the agent's file has {{fact 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard errors}} errors, {{fact 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard warnings}} warnings and {{fact 45-proofs-in-an-ai-world/ai/1-green-report/output/Scoreboard sorries}} uses of `sorry`. Name three ways that report can be true and the work wrong. One of the three is in the contract, not in the agent's file.

This chapter is about proofs that a machine proposes and Lean checks: how AI provers search, what they prove when the statement is not yours, how to audit a package you did not write, how to work with an assistant while you keep the statements, and what large formalizations show.

## Before you start

**Assumed knowledge:** witnesses (12-02), mutants and kills (12-04), the trust ladder (12-05) and the six audit questions (12-06); `grind` and `try?` (10-03, 10-04) and `exact?` (11-03); a contract and `./prove ai-check --against` (26-05 or 36-05); the sandbox (41-05); macros (43-05). No machine learning is assumed, and no exercise needs an API key, an account or a network: every AI output here is a canned file.

**Time:** about {{time 45 code}} on the Code lens, {{time 45 math}} on the Math lens and {{time 45 both}} on Both.

## Who finds this chapter hard, and why

- **Engineers** trust a green pipeline and a confident summary.
- **Mathematicians** read a short statement quickly, past a missing clause.
- **Students** take an agent's report as a grade.
- **Self-learners** meet headlines about AI and famous theorems; here, proved, formalized and checked come apart.
- **Main misconception (M1):** if Lean accepts the file, the result is correct.

## Lessons

| ID | Lesson | What it covers |
|---|---|---|
| 45-01 | How AI provers work | a model proposes, Lean checks; pass@k; the local baseline |
| 45-02 | The specification problem | three ways a green report misleads; gaps in the taxonomy's words |
| 45-03 | Auditing an AI proof | the six-step audit loop; the taxonomy as questions |
| 45-04 | Proving with an assistant | skeleton first; where an agent's code runs |
| 45-05 | What large AI-assisted formalizations show | proved, formalized, checked; four projects |

Each lesson has a Warm-up, a Core in a code and a math variant (the math variant of 45-05, `45-05-ex2m`, lives in the math package), and a read-the-proof-state item. Also here: a Stretch, the review, three AI items, a Mixed item, and Gate 45, which audits six agent packages; its twin audits six others.

## Run it

```sh
./prove check 45-01
./prove check --gate 45
```

## What next

Chapter 45 is the last chapter of the software Mastery path; on the mathematics Mastery path, chapter 46, Mathlib in depth (`math/chapters/46-mathlib-in-depth/`), comes next. Then each path ends the same way, and `./prove next` names your next step:

- **A metaprogramming capstone, one of two.** `reflect` (`capstones/reflect/`) extends 44-04's `decide_prop` into `taut`, a tactic that proves every propositional tautology by reflection: pick it if you want to build automation. `audit-tool` (`capstones/audit-tool/`) automates this chapter's audit loop (45-03) and the trust ladder of 41-05 as a Lean command, `#audit`, that reports each theorem's axioms, unused hypotheses and clashing hypotheses: pick it if you will review proofs others wrote, people's or an agent's.
- **Two mastery drills** (`drills/mastery/D1/` and `D2/`): two hours each, on a blank page, in a domain no lesson has used, graded like a gate.

Mastery is something you show, not a grade the site gives. The [Mastery page](https://indicogni.com/learn/prove-it/mastery/) lists, for your path, every item: each gate on the path passed once without opening hint 3 or 4, the checkpoints, two capstones (your branch's and a metaprogramming one), the two drills, and your calibration, which is shown and never graded.

Chapter 00 opened with a claim that held for forty cases and failed at the next. Here the proofs may come from a machine, and the question is the same one: which statement did the checker settle, and is it the one you meant?

## Elsewhere

Web version: https://indicogni.com/learn/prove-it/45-proofs-in-an-ai-world/. `CONCEPTS.md` recaps, `HINTS.md` holds hints and rubrics, and solutions are in `solutions/chapters/45-proofs-in-an-ai-world/` (math-lens items: `math/solutions/…`).
