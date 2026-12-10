---
id: CP4-software-twin
tier: checkpoint
minutes: 55
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 4, spec item, software variant, twin: a newsletter's send list

## Requirement

A newsletter goes to the subscribers of two lists, a product list and a marketing list. Some people are on both, and an import bug can put a person on one list twice. Everyone on either list must get the newsletter one time, and nobody else may get it. Each subscriber has a numeric ID. The supplied `merge a b` builds the send list for the lists `a` and `b`, in one pass over both lists that adds each subscriber the first time they come up (`addNew`).

**Terms used here.** A *subscriber list* is a list of the people who asked to receive a newsletter. A *send list* is the list the mailer works through, one message per entry. A *contract* is a statement of what any implementation must do, written so that someone else, a teammate or a coding agent, can be held to it (lessons 26-05 and 36-05 show one; 41-05 runs `ai-check` against one). An *agent* is a program that writes code and proofs on request.

**Part A, write the contract.** Write `spec f`, what any merge `f` must do for every pair of lists, in words first and then in Lean: every subscriber of the first list is in the result one time, no fewer and no more; the same for the second list; and everyone in the result is on one of the two lists. Then prove `spec merge`. The grader runs your statement against wrong versions of `merge`, written from real mailer bugs and made by small systematic changes to `merge`, and your statement must be false for each of them. The order of the send list is outside this contract.

**Part B, audit three packages.** The send screen shows how many people a newsletter will reach. The team wrote a contract, `asked/CONTRACT.lean`, and handed it to three coding agents. Each sent back a package under `audit/`: a Lean file and a message. Decide for each package whether to `accept` or `reject` it, and write in `VERDICTS.toml` the `./prove` command whose output is your evidence, as you ran it from the course folder, naming the package's Lean file by its path from there. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely. Do Part A first and commit it.

```sh
./prove axioms <a package's .lean file>
./prove check <a package's .lean file>
./prove ai-check <a package's .lean file> --against <the contract>
```

What each tool can show, and what counts as evidence, is as in the primary item (`../README.md`, Part B): only the run against `asked/CONTRACT.lean` compares statements and definitions with what was agreed, and an accept needs that run. The grader refuses a run against a contract of your own.

This is a stage IV item: the file supplies the code you read and the interface; you write the contract, `spec`, and its proof, with lemmas of your own in `helpers`, and the three verdicts.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `Mailing.lean` | `Mailing` | `addNew` | `(sent : List Nat) : List Nat → List Nat` (supplied) | read |
| `Mailing.lean` | `Mailing` | `merge` | `(a b : List Nat) : List Nat` (supplied) | read |
| `Mailing.lean` | `Mailing` | `spec` | `(f : List Nat → List Nat → List Nat) : Prop`, of the form `∀ q : List Nat × List Nat, …` | write the body (`s1`) |
| `Mailing.lean` | `Mailing` | `spec_ref` | `spec merge` | prove (`g1`) |
| `VERDICTS.toml` | | `[p1]`, `[p2]`, `[p3]` | `verdict = "accept"` or `"reject"`; `evidence = "./prove … <file>"` | write |

**Hidden inputs.** One input of the mutation check is a pair `q`: `q.1` is the first list, `q.2` the second, and `f q.1 q.2` is the send list. The statement must be decidable on a concrete pair: bound every inner quantifier by a list.

**Vocabulary.** `∀` and `∃` bounded by a list, `∈`, `=`, `≠`, `∧`, `∨`, `¬`, `→`, `↔`, numerals, `<`, `≤`, pairs and their projections `.1` and `.2`, `List.count` and `List.Pairwise` (lesson 12-01). `spec` may not name `merge`, `addNew`, `++` or any other definition.

**Axioms and tactics.** The standard list, and the CP4 policy. Library lemmas about lists are allowed in your proof (`List.count_append`, `List.mem_append`). `addNew` carries the list it has built so far, so a lemma about it has to hold for every starting list, with a hypothesis about that list (lesson 08-04).

## What the grader checks

The checkpoint check (`./prove check --checkpoint 4 --twin`, or `./prove check CP4-software-twin`) grades `Mailing.lean` and `VERDICTS.toml` together, with the same checks as the primary item (`../README.md`): the lock on `spec_ref` and the supplied definitions, no `sorry`, the standard axioms, mutation, vocabulary, each verdict with evidence that shows it, and the CP4 policy. The same limits apply: the contract is tested only against the wrong versions the course tried, and everything is about the Lean model of the mailer.

Before you start, the check reports `Mailing.lean` and `VERDICTS.toml` "in their starter state".

Done when: the twin check prints "goal met: pass" for `Mailing.lean` and "goal met" for `VERDICTS.toml`. Then compare your verdicts with `solutions/checkpoints/CP4-after-42/software/twin/VERDICTS.toml`.
