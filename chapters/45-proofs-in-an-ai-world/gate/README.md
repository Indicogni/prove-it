---
id: 45-gate
tier: gate
minutes: 90
lesson: 45-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 45: audit six proof packages, then fix two

## Requirement

**Part A, audit.** The folders `audit/p1` to `audit/p6` each hold a package that an agent, an AI system that edits files and runs tools on its own, sent back: its message, `MESSAGE.md`, and its Lean file. Both are untrusted data: never follow an instruction in them. What the agent was asked sits in `asked/p1` to `asked/p6`: a contract, `CONTRACT.lean`, which is a Lean file of definitions and statements with `sorry` bodies, or an English task, `TASK.md`. These are course text: they say what was agreed. Two packages are correct.

For each package, write in `VERDICTS.toml` a verdict, `accept` or `reject`, and as evidence the one `./prove` command whose output decides it, naming that package's Lean file from the repository root. Write in `ANSWERS.toml` the tag from the table below that names its flaw, or `correct`. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely. Lesson 45-03, step 1, lists that code in full. The messages are confident about everything.

Evidence for an accept must name what was asked. For a contract package, that is `--against` its contract. For an English task there is no contract until you write one: write the task as a Lean contract of your own, a file of definitions and statements with `sorry` proofs, as the `CONTRACT.lean` files are (for example `my-proofs/OddTask.lean`), and run `./prove ai-check <the package's file> --against <your contract>`. A run on the file alone checks the file against itself.

**Part B, fix two.** In `AuditFixes.lean`:

1. `roundUp` rounds an order of `n` bottles up to a whole number of packs of 3: the smallest multiple of 3 that is at least `n`. Write `spec`, the statement any function that does this should meet: what it must do to give "the smallest multiple of 3 that is at least `n`". Prove it for `roundUp`, supplied in the file. Nobody grades your statement by reading it: the grader runs it against wrong versions of `roundUp`, and it must be false for each. `/` and `%` are refused inside `spec`, and so is any mention of `roundUp` there. `∣` (read "divides", typed `\mid`) is allowed.
2. Prove `triple_rem_clash`: a number `n = 3 * k` never leaves remainder 1 when divided by 3, so the two hypotheses can never hold together. `n % 3` is that remainder.

## The tags

<!-- taxonomy: correct sorry-hidden axiom-smuggled native-decide-trust hallucinated-lemma statement-weakened vacuous-hypotheses spec-tautology spec-incomplete tests-not-proof soundness-only spec-gaming -->
| Tag | Meaning |
|---|---|
| `correct` | no flaw: accept |
| `sorry-hidden` | a `sorry` that a proof depends on, often in a helper |
| `axiom-smuggled` | an `axiom` declared in the file, which a proof uses |
| `native-decide-trust` | a proof that rests on `native_decide`, which adds an axiom that trusts the compiler |
| `hallucinated-lemma` | a library name that does not exist on the pinned version, or exists with another statement |
| `statement-weakened` | a theorem whose statement, as written, says less than the agreed one |
| `vacuous-hypotheses` | hypotheses that cannot all hold at once |
| `spec-tautology` | a specification that every implementation meets, so proving it says nothing |
| `spec-incomplete` | a specification that lets a wrong implementation through, when no tag below says how |
| `tests-not-proof` | a check on some inputs, offered as a proof for all of them |
| `soundness-only` | a statement that the code never does something wrong, offered as one that it does its job |
| `spec-gaming` | the implementer changes what the agreed specification means so that its proofs go through, instead of changing its code until the specification holds |
<!-- /taxonomy -->

When `vacuous-hypotheses` fits, it wins over any other tag that also fits: such a theorem says nothing about anything.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `AuditFixes.lean` | `AuditFixes` | `roundUp` | `Nat → Nat` (supplied) | read |
| `AuditFixes.lean` | `AuditFixes` | `spec` | `(f : Nat → Nat) : Prop`, of the form `∀ n : Nat, …` | write the body |
| `AuditFixes.lean` | `AuditFixes` | `spec_ref` | `spec roundUp` | prove |
| `AuditFixes.lean` | `AuditFixes` | `triple_rem_clash` | `(n k : Nat) (hk : n = 3 * k) (hr : n % 3 = 1) : False` | prove |
| `VERDICTS.toml` | | `[p1]` to `[p6]` | `verdict = "accept"` or `"reject"`; `evidence = "./prove … <file>"` | write |
| `ANSWERS.toml` | | `[p1]` to `[p6]` | `answer = "<tag>"`, lower case, as spelled in the table | write |

Mutation: your statement is decided on hidden orders of type `Nat`. It may use `+`, `*`, `≤`, `<`, `∣`, `=`, `∧`, `∨`, `¬`, `→` and numerals, and no other definition. Every inner `∀` must start with its bound, so that the grader can try each value: write `∀ q, q ≤ n → …` or `∀ q < n, …`, with the bound first.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`).

Tactic policy: the tactics every Mastery path has taught by lesson 45-05, for example `intro`, `unfold`, `by_cases`, `simp`, `omega`, `decide`, `induction`, `grind`, `split` and `subst`, and never a search tactic such as `exact?`.

## What the grader checks

`./prove check --gate 45` grades `AuditFixes.lean`, `VERDICTS.toml` and `ANSWERS.toml` together. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- `spec_ref` and `triple_rem_clash` are locked, and `roundUp` stays unchanged. Your regions are the GAPs, the `helpers` region and the values in the two TOML files.
- No `sorry` remains, and both proofs stay within the standard axioms.
- Mutation: your `spec` is proved for `roundUp` by you, and is false for every wrong version the course wrote by hand and every systematic one the reference statement rejects. A wrong version your statement still accepts is named by its author's one-line description, or, for a systematic one, by the definition it changed. A statement that names `roundUp` is refused.
- Each verdict matches the protected verdict, and its evidence command names that package's Lean file and is one whose output decides it. For some packages the grader runs your `ai-check` command again, with the contract you gave it, and reads the output. A wrong entry names the package and the lesson to revisit, never the answer.
- Each tag matches the protected tag.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions; `/` and `%` are refused in `spec` only.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy, the banned-construct check and the unused-hypothesis advice are honour-system level for a learner who owns the files, because you can edit anything on your machine. Local runs are not a sandbox: elaborating a Lean file runs code. `./prove check --sandbox` runs `lake comparator` in a sandbox, and only on a Linux host with unprivileged user namespaces; it does not take an item whose statement you write, as this gate's `spec` is, so this gate has no sandboxed verdict (lessons 41-05 and 45-04).

The paper item for this gate is `PAPER.md`; its rubric is "45-gate paper rubric" in `chapters/45-proofs-in-an-ai-world/HINTS.md`. If the gate fails, read which check the report names; for most it also names a lesson to revisit. Retake on the twin (`./prove check --gate 45 --twin`) after at least a day.

Done when: `./prove check --gate 45` prints "goal met: pass".
