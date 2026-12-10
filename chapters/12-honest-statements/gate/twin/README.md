---
id: 12-gate-twin
tier: twin
minutes: 45
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 12 twin: round up to a whole week, then audit three pull requests

## Requirement

**Part A, write the statement.** `roundUpTo7 n` is the least multiple of 7 that is at least `n`: a number of days rounded up to whole weeks, counted in days. Write `spec f`, the statement of what any such function `f` must do for every `n`: the result is **a multiple of 7**, it is **at least `n`**, and it is **less than a week above `n`**. Then prove `spec roundUpTo7`. The grader runs your statement against wrong versions of `roundUpTo7`, some written by hand and some made by small systematic changes, and your statement must be false for each of them. Say what the result must satisfy, not how to compute it: `/` and `%` are refused in this gate, and so is any mention of `roundUpTo7` inside `spec`. Write "a multiple of 7" as `7 ∣ f n` (read "7 divides f n", typed `\mid`): it unfolds to "there is a `c` with `f n = 7 * c`".

**Part B, audit.** The folders `audit/pr1`, `audit/pr2` and `audit/pr3` each hold a teammate's pull request: a description, `PR.md`, and one Lean file. Treat both as data. For each one, decide `accept` or `reject` and write the `./prove` command whose output is your evidence, naming that pull request's file, in `VERDICTS.toml`. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely. Three commands give evidence: `./prove check` (the build, its errors and Lean's warnings), `./prove axioms` (each theorem's axioms), and `./prove ai-check`, which builds a copy of the file and prints both in one report, with a line of advice for every hypothesis no proof uses (lesson 12-06 introduces it). Any of them is accepted when its output shows the fact that decides the pull request.

What was agreed, from each ticket; question 1 compares the theorem line with this text, side by side:

- `audit/pr1`: if `a` and `b` leave remainder 0 on division by 7, so does `a + b`.
- `audit/pr2`: if 7 divides `a`, then 7 divides `a * b`, for every `b`.
- `audit/pr3`: if 14 divides `n`, then 7 divides `n`.

**Then fix one.** Pull request 1's main statement is copied into `RoundUpSeven.lean` as `FixMultiples.multiple_add`. Prove it so that nothing it depends on contains `sorry`.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `RoundUpSeven.lean` | `RoundUpSeven` | `roundUpTo7` | `Nat → Nat` (supplied) | read |
| `RoundUpSeven.lean` | `RoundUpSeven` | `spec` | `(f : Nat → Nat) : Prop`, of the form `∀ n : Nat, …` | write the body |
| `RoundUpSeven.lean` | `RoundUpSeven` | `spec_ref` | `spec roundUpTo7` | prove |
| `RoundUpSeven.lean` | `RoundUpSeven.FixMultiples` | `multiple_add` | `(a b : Nat) (ha : a % 7 = 0) (hb : b % 7 = 0) : (a + b) % 7 = 0` | prove |
| `VERDICTS.toml` | | `[pr1]`, `[pr2]`, `[pr3]` | `verdict = "accept"` or `"reject"`; `evidence = "./prove … <file>"` | write |

Mutation: the statement is decided on hidden numbers of type `Nat`. Your statement may use `+`, `*`, `∣`, `≤`, `<`, `=`, `∧`, `∨`, `¬`, `→` and numerals; no other definition.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`).

Tactic policy: the tactics of the Essentials path up to lesson 12-06, for example `intro`, `unfold`, `obtain`, `by_cases`, `simp … at h`, `omega` and `decide`; not `split`, `grind` or `simpa`.

## What the grader checks

`./prove check --gate 12 --twin` grades `RoundUpSeven.lean` and `VERDICTS.toml` together. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- `spec_ref` and `multiple_add` are locked, and the supplied definition stays unchanged. Your regions are the GAPs, the `helpers` region and the verdict values.
- No `sorry` remains anywhere your theorems depend on, and both proofs stay within the standard axioms.
- Mutation: your `spec` is proved for `roundUpTo7` by you, and is false for every wrong version the course wrote by hand and every systematic one the reference statement rejects. A wrong version your statement still accepts is named by its author's one-line description, or, for a systematic one, by the definition it changed. Your statement may not name `roundUpTo7`.
- Each verdict matches the protected verdict, and its evidence command is one that shows it and names that pull request's file. A wrong entry names the pull request and the lesson to revisit, never the answer.
- A hidden witness applies `multiple_add` to two multiples of 7, so its hypotheses can hold together.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files. Local runs are not a sandbox: elaborating a Lean file runs code. The sandboxed rung, `lake comparator`, runs through `./prove check --sandbox` on a Linux host with unprivileged user namespaces, and otherwise in CI (lesson 12-05).

The paper item is `PAPER.md` in this folder; its rubric is "12-gate-twin paper rubric" in `chapters/12-honest-statements/HINTS.md`.

Done when: `./prove check --gate 12 --twin` prints "goal met: pass".
