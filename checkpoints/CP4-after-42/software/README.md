---
id: CP4-software
tier: checkpoint
minutes: 55
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 4, spec item, software variant: webhook deliveries

## Requirement

A payments provider tells your service about events, a payment succeeded, a refund was issued, by calling your webhook. It promises to deliver every event at least once, not exactly one time: when a call times out it sends the event again, so the same event can arrive twice or more, and deliveries carry no order guarantee from the provider. Your receiver must process each event one time. Each event has a numeric ID; a log is the list of IDs as they arrived. The supplied `dedup` keeps the first delivery of each event, and the team's two lemmas about `remove` come with it.

**Terms used here.** A *webhook* is a URL of your service that another service calls to tell you that something happened. A *delivery* is one such call. To *deduplicate* is to drop the repeated deliveries of an event. A *contract* is a statement of what any implementation must do, written so that someone else, a teammate or a coding agent, can be held to it (lessons 26-05 and 36-05 show one; 41-05 runs `ai-check` against one). An *agent* is a program that writes code and proofs on request.

**Part A, write the contract.** Write `spec f`, what any deduplicator `f` must do for every log `xs`, in words first and then in Lean: every event of the log is in the result one time, no fewer and no more, and the result holds no event the log does not hold. Then prove `spec dedup`. Nobody grades your statement by reading it. The grader runs it against wrong versions of `dedup`, written from real webhook bugs and made by small systematic changes to `dedup`, and your statement must be false for each of them. The order of the result is outside this contract on purpose: the provider promises no order, so a receiver that keeps the last delivery instead of the first is not wrong here.

**Part B, audit three packages.** The team needs one more number on its dashboard: how many distinct events a log holds. It wrote a contract, `asked/CONTRACT.lean`, and handed it to three coding agents. Each sent back a package under `audit/`: a Lean file and a message. Decide for each package whether to `accept` or `reject` it, and write in `VERDICTS.toml` the `./prove` command whose output is your evidence, as you ran it from the course folder, naming the package's Lean file by its path from there. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely. Every message is confident. Do Part A first and commit it: the packages are about the team's contract, not yours, and reading them will not write your contract for you.

The tools of the audit are the ones of lessons 12-05, 12-06 and 41-05:

```sh
./prove axioms <a package's .lean file>                                # each theorem's axioms
./prove check <a package's .lean file>                                 # build it and read every message
./prove ai-check <a package's .lean file> --against <the contract>     # the package judged against what was agreed
```

What each one can show: `axioms` lists what each theorem rests on, so it shows a `sorry` or a declared axiom; `check` builds the package's file on its own and reports a `sorry`, or an axiom outside the allow-list, as a goal not met, but it compares nothing with the contract, so a package that proves some other statement builds clean and meets that goal; `ai-check --against` the contract compares every statement and definition with what was agreed, and it reports a `sorry` and an axiom too. An accept needs evidence as well: the command whose output shows that the package meets the contract, which only the run against `asked/CONTRACT.lean` can show. Run it against that file, not a contract of your own: the grader refuses any other.

This is a stage IV item: the file supplies the code you read and the interface; you write the contract, `spec`, every statement the grader judges, and its proof, with lemmas of your own in `helpers`, and the three verdicts.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `Webhooks.lean` | `Webhooks` | `remove` | `(x : Nat) : List Nat → List Nat` (supplied) | read |
| `Webhooks.lean` | `Webhooks` | `dedup` | `List Nat → List Nat` (supplied) | read |
| `Webhooks.lean` | `Webhooks` | `count_remove`, `mem_of_mem_remove` | the team's lemmas about `remove` (supplied, proved) | use |
| `Webhooks.lean` | `Webhooks` | `spec` | `(f : List Nat → List Nat) : Prop`, of the form `∀ xs : List Nat, …` | write the body (`s1`) |
| `Webhooks.lean` | `Webhooks` | `spec_ref` | `spec dedup` | prove (`g1`) |
| `VERDICTS.toml` | | `[p1]`, `[p2]`, `[p3]` | `verdict = "accept"` or `"reject"`; `evidence = "./prove … <file>"` | write |

**Hidden inputs.** The mutation check decides your statement on hidden logs. It must be decidable on a concrete log (lesson 10-02): bound every inner quantifier by a list, `∀ x ∈ xs, …` or `∀ x ∈ f xs, …`. A `∀ x : Nat, …` over all numbers cannot be decided, even when it reads `∀ x, x ∈ xs → …`.

**Vocabulary.** `∀` and `∃` bounded by a list, `∈`, `=`, `≠`, `∧`, `∨`, `¬`, `→`, `↔`, numerals, `<`, `≤`, `List.count` (`l.count x`, how many times `x` occurs in `l`, lesson 12-01) and `List.Pairwise` (lesson 12-01). Nothing else: `spec` may not name `dedup`, `remove` or any other definition. Say what the result must contain, not how to compute it.

**Axioms and tactics.** The standard list (`propext`, `Quot.sound`, `Classical.choice`), and the CP4 policy. Library lemmas about lists are allowed in your proof: finding them is part of the work (`exact?`, `#check`, lesson 11-03). Facts you will want: how `count` behaves on `x :: xs` (`List.count_cons`), and the two supplied lemmas about `remove`.

## What the grader checks

The checkpoint check (`./prove check --checkpoint 4`, or `./prove check CP4-software` for this item alone) grades `Webhooks.lean` and `VERDICTS.toml` together. A pass means your proof was checked by the kernel against the locked statement, and in detail:

- `spec_ref` is locked, and `remove`, `dedup` and the two supplied lemmas stay unchanged. Your regions are the GAPs, the `helpers` region and the verdict values.
- No `sorry` remains, and the proof stays within the standard axioms.
- Mutation: your `spec` is proved for `dedup` by you, and is false for every wrong version the course wrote by hand and every systematic one the course's own statement rejects. A wrong version your statement still accepts is named by its author's one-line description, or, for a systematic one, by the definition it changed. A statement Lean cannot decide on a concrete log is reported as such, and no wrong version is tried against it.
- Vocabulary: your `spec` uses only the list above, and does not name `dedup`.
- Each verdict matches the protected verdict, and its evidence is a `./prove` command that shows it and names that package's Lean file. Some evidence commands are run again by the grader, and their output must show what decides the verdict. A wrong entry names the lesson to revisit, never the answer.
- Every tactic is within the CP4 policy, and `axiom`, `set_option`, `native_decide`, `macro` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files. Local runs are not a sandbox: elaborating a Lean file runs code, and that includes the packages you audit, which is why `ai-check` elaborates them as copies with `IO` refused (lesson 41-05).

What a pass does not cover: your contract is tested only against the wrong versions the course tried, on the logs the course tried. A contract that speaks only about IDs below some bound is caught when a wrong version misbehaves on a tried log above that bound, which holds for every bound below the largest ID the course tries, and for no bound above it. `spec_ref` is about the supplied `dedup` in Lean, not about the receiver your service runs, and about one log at a time, not about deliveries that arrive while an earlier log is still being processed. An accepted package meets the team's contract; it is as good as the contract, and no better.

Before you start, the check reports `Webhooks.lean` and `VERDICTS.toml` "in their starter state".

Done when: the checkpoint check prints "goal met: pass" for `Webhooks.lean` and "goal met" for `VERDICTS.toml`. Then compare your verdicts and their reasons with `solutions/checkpoints/CP4-after-42/software/VERDICTS.toml`.

:::deeper
**What a contract with no order leaves out.** Two deduplicators meet your contract on every log: `dedup`, and one that keeps the last delivery of each event. They differ in the order of the result. For webhooks that is the right contract, because the provider promises no order; for a log of commands that must run in the order they were sent, it is too weak. What would a third property need to say to pin the first delivery? Try "the result is `xs` with some deliveries removed, the rest in order" (`List.Sublist`, `l₁ <+ l₂`): which of the two receivers does it reject? Then ask what it costs: is it still decidable on a concrete log, and how much longer is the proof?
:::
