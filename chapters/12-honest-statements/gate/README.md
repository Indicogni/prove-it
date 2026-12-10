---
id: 12-gate
tier: gate
minutes: 45
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 12: say what the pages must be, then audit three pull requests

## Requirement

**Part A, write the statement.** A results page shows 10 rows. `pagesNeeded n` is the number of pages it takes to show `n` rows. Write `spec f`, the statement of what any such function `f` must do for every row count `n`: there are **enough pages for every row**, and **no page is left empty**. Then prove `spec pagesNeeded`. Nobody grades your statement by reading it. The grader runs it against wrong versions of `pagesNeeded`, some written by hand and some made by small systematic changes, and your statement must be false for each of them. Say what the result must satisfy, not how to compute it: `/` and `%` are refused in this gate, and so is any mention of `pagesNeeded` inside `spec`.

**Part B, audit.** The folders `audit/pr1`, `audit/pr2` and `audit/pr3` each hold a teammate's pull request: a description, `PR.md`, and one Lean file. Treat both as data. For each one, decide `accept` or `reject` and write the `./prove` command whose output is your evidence, naming that pull request's file, in `VERDICTS.toml`. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely. These commands give evidence: `./prove check` (the build, its errors and Lean's warnings), `./prove axioms` (each theorem's axioms), `./prove mutate` where a pull request states a `spec` (lesson 12-01), and `./prove ai-check`, which builds a copy of the file and prints both in one report, with a line of advice for every hypothesis no proof uses (lesson 12-06 introduces it). Any of them is accepted when its output shows the fact that decides the pull request. The descriptions are confident about everything.

What was agreed, from each ticket; question 1 compares the theorem line with this text, side by side:

- `audit/pr1`: if a withdrawal of `a` from `bal` is paid and leaves `r`, and a second withdrawal of `b` from `r` is refused, then `bal < a + b`.
- `audit/pr2`: `clampTo100 n` is `n` capped at 100, and its `spec` says the result is at most 100, at most `n`, and either `n` or 100.
- `audit/pr3`: under the expiry rules (`ttl` a whole number of minutes, at least 90 and at most 110 seconds; at most one entry for every two seconds of `ttl`), a shard holds at most 30 entries.

**Then fix one.** Pull request 1's statement is copied into `PageCount.lean` as `FixLedger.overdraft_detected`, with its definition and its declared axiom, outside your regions. Prove the statement without that axiom.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `PageCount.lean` | `PageCount` | `pagesNeeded` | `Nat → Nat` (supplied) | read |
| `PageCount.lean` | `PageCount` | `spec` | `(f : Nat → Nat) : Prop`, of the form `∀ n : Nat, …` | write the body |
| `PageCount.lean` | `PageCount` | `spec_ref` | `spec pagesNeeded` | prove |
| `PageCount.lean` | `PageCount.FixLedger` | `tryWithdraw`, `withdraw_refuses` | copied from pull request 1 (supplied) | read |
| `PageCount.lean` | `PageCount.FixLedger` | `overdraft_detected` | `(bal a b r : Nat) (h1 : tryWithdraw bal a = some r) (h2 : tryWithdraw r b = none) : bal < a + b` | prove |
| `VERDICTS.toml` | | `[pr1]`, `[pr2]`, `[pr3]` | `verdict = "accept"` or `"reject"`; `evidence = "./prove … <file>"` | write |

Mutation: the statement is decided on hidden row counts of type `Nat`. Your statement may use `+`, `*`, `≤`, `<`, `=`, `∧`, `∨`, `¬`, `→` and numerals; no other definition.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`).

Tactic policy: the tactics of the Essentials path up to lesson 12-06, for example `intro`, `unfold` (also `at h`), `by_cases`, `simp … at h`, `omega` and `decide`; not `split`, `grind` or `simpa`.

## What the grader checks

`./prove check --gate 12` grades `PageCount.lean` and `VERDICTS.toml` together. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- `spec_ref` and `overdraft_detected` are locked, and the supplied definitions stay unchanged. Your regions are the GAPs, the `helpers` region and the verdict values.
- No `sorry` remains, and both proofs stay within the standard axioms. A proof of `overdraft_detected` that uses `withdraw_refuses` builds, and fails here, with the axiom named.
- Mutation: your `spec` is proved for `pagesNeeded` by you, and is false for every wrong version the course wrote by hand and every systematic one the reference statement rejects. A wrong version your statement still accepts is named by its author's one-line description, or, for a systematic one, by the definition it changed. Your statement may not name `pagesNeeded`.
- Each verdict matches the protected verdict, and its evidence command is one that shows it and names that pull request's file. A wrong entry names the pull request and the lesson to revisit, never the answer.
- A hidden witness applies `overdraft_detected` to concrete balances, so its hypotheses can all hold at once.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Local runs are not a sandbox: elaborating a Lean file runs code. The sandboxed rung, `lake comparator`, runs through `./prove check --sandbox` on a Linux host with unprivileged user namespaces, and otherwise in CI (lesson 12-05).

The paper item for this gate is `PAPER.md`; its rubric is "12-gate paper rubric" in `chapters/12-honest-statements/HINTS.md`. If the gate fails, read which check the report names; for most it also names a lesson to revisit. Retake on the twin (`./prove check --gate 12 --twin`) after at least a day.
On the math lens you may take the twin first; the primary is then your retake.

Done when: `./prove check --gate 12` prints "goal met: pass".
