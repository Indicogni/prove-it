---
id: CP4-math-twin
tier: checkpoint
minutes: 55
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 4, spec item, mathematics variant, twin: the cycle of a schedule

## Requirement

A signal's schedule is a function `s : Nat → Nat`: its state at each minute, a number for each colour or level. A traffic light that stays two minutes in each of three colours repeats after six minutes; a beacon that is always on repeats after one. **The cycle of a schedule is the shortest number of minutes after which it is the same schedule**: move every minute `c` minutes on, and each state equals the state it lands on, and no shorter shift above zero does that. A schedule that never comes back has no cycle, and 0 minutes, which every schedule survives, do not count.

**Terms used here.** To *shift* a schedule by `c` is to compare each state `s n` with the state `c` minutes later, `s (n + c)`. A *contract* is a statement of what a delivery must prove, written so that someone else, a colleague or a proving agent, can be held to it (lessons 36-05 and 26-05; 41-05 runs `ai-check` against one). An *agent* is a program that writes proofs on request.

**Part A, write the definition and prove the theorems.** Write `CycleOf s c` in Lean from the sentence in bold, in words first, and prove the locked theorems below it in `Cycle.lean`: schedules whose cycle you know and a family of them, numbers that are not the cycle of a schedule, a schedule with no cycle, a family of wrong cycles, and consequences of the definition. If a theorem resists, ask first whether your definition says what the sentence says.

**Part B, audit three packages.** A signals team needs two facts about return times, and its definition `Returns s c` says that every state comes back `c` minutes later, with no "shortest". It wrote a contract, `asked/CONTRACT.lean`, and handed it to three proving agents. Decide for each package under `audit/` whether to `accept` or `reject` it, and write in `VERDICTS.toml` the `./prove` command whose output is your evidence, naming the package's Lean file by its path from the course folder. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely.

```sh
./prove axioms <a package's .lean file>
./prove check <a package's .lean file>
./prove ai-check <a package's .lean file> --against <the contract>
```

What each tool can show, and what counts as evidence, is as in the primary item (`../README.md`, Part B): only the run against `asked/CONTRACT.lean` compares statements and definitions with what was agreed, and an accept needs that run. The grader refuses a run against a contract of your own. Do Part A first and commit it.

This is a stage IV item, in the form the primary item describes: the statement you write is the definition, `CycleOf`, and the locked theorems grade it by kills.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `Cycle.lean` | `Cycle` | `CycleOf` | `(s : Nat → Nat) (c : Nat) : Prop` | write the body (`s1`) |
| `Cycle.lean` | `Cycle` | `light`, `beacon`, `pulse`, `wave`, `count`, `ticks` | the schedules (supplied) | read |
| `Cycle.lean` | `Cycle` | the theorems from `cycle_light` to `cycle_two` | (locked) | prove (`g1` to `g13`) |
| `VERDICTS.toml` | | `[p1]`, `[p2]`, `[p3]` | `verdict = "accept"` or `"reject"`; `evidence = "./prove … <file>"` | write |

**Vocabulary, axioms and tactics.** As in the primary item (`../README.md`): `CycleOf` uses logic, `<`, `≤`, `≠`, numerals and arithmetic, no other definition; the standard axioms; the CP4 policy; library lemmas allowed in proofs.

## What the grader checks

The twin check (`./prove check --checkpoint 4 --twin`, or `./prove check CP4-math-twin`) grades `Cycle.lean` and `VERDICTS.toml` together, with the same checks as the primary item: the locks, no `sorry`, the standard axioms, the kills, hidden witnesses, vocabulary, each verdict with evidence that shows it, and the CP4 policy. The same limits apply.

Before you start, the check reports `Cycle.lean` and `VERDICTS.toml` "in their starter state".

Done when: the twin check prints "goal met: pass" for `Cycle.lean` and "goal met" for `VERDICTS.toml`. Then compare your verdicts with `solutions/checkpoints/CP4-after-42/math/twin/VERDICTS.toml`.
