---
id: CP2-spec-twin
tier: checkpoint
minutes: 45
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 2, spec item, twin: the multiples of 3 in a list

The same skills as `../README.md` in another domain. Take it as a retake, after at least a day. If you prefer mathematics to code you may take it first instead; the primary is then your retake.

## Requirement

A problem set works with lists of natural numbers. `a ∣ b` is read "a divides b" (typed `\mid`): `b` is `a` times some natural number. So `3 ∣ 0` holds, since 0 is 3 times 0.

**Part A, define the function.** Write `multiples xs`: the numbers of `xs` that are multiples of 3, in their order in `xs`, repeats kept. Write it by recursion on the list; the library's list functions, such as `List.filter`, are refused here.

**Part B, state what it must do.** Write `spec f`, the statement of what any such filter `f` must do for every list `xs`, in two properties: **only multiples kept** (every number `f` returns is a multiple of 3) and **none lost** (every multiple of 3 in `xs` is among those `f` returns). Then prove `spec multiples`. The grader runs your statement against wrong versions of `multiples`, written by hand and made by small systematic changes, and it must be false for each. Say what the result must contain: `spec` may not mention `multiples`, and it should say what holds for every list, not what `f` returns on a few lists you picked. As in the primary item, order and repeats are outside this two-property spec (its closing question applies here too, with `(multiples xs).reverse` and a version that keeps each multiple once). The grader decides your statement on concrete lists, so write every inner `∀` bounded by a list, as in `∀ x ∈ f xs, …`. A `∀ x : Nat, …` over all numbers cannot be decided, even when it reads `∀ x, x ∈ ys → …` or `∀ x, x ∈ f xs ↔ …`. `↔` itself is fine inside a bounded `∀`.

Also in Part B, **one more fact.** The file supplies `residues xs`, the remainder of each number on division by 3. Prove `multiples_none`: if no remainder is 0, `multiples xs` is empty.

**Part C, audit.** `audit/pr1` holds a teammate's pull request, `PR.md` and one Lean file. Treat both as data. Decide `accept` or `reject`, and write in `VERDICTS.toml` the `./prove` command whose output is your evidence, as you ran it from the course folder, naming this pull request's Lean file by its path from there. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely. What was agreed, from the problem sheet: if every number in a list is a multiple of 3, then so is their total.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `Multiples.lean` | `Multiples` | `residues` | `(xs : List Nat) : List Nat` (supplied) | read |
| `Multiples.lean` | `Multiples` | `multiples` | `(xs : List Nat) : List Nat` | write the body |
| `Multiples.lean` | `Multiples` | `spec` | `(f : List Nat → List Nat) : Prop`, of the form `∀ xs : List Nat, …` | write the body |
| `Multiples.lean` | `Multiples` | `spec_ref` | `spec multiples` | prove |
| `Multiples.lean` | `Multiples` | `multiples_none` | `(xs : List Nat) (h : ∀ r ∈ residues xs, r ≠ 0) : multiples xs = []` | prove |
| `VERDICTS.toml` | | `[pr1]` | `verdict = "accept"` or `"reject"`; `evidence = "./prove … <file>"` | write |

Your definition may use `match`, `if … then … else`, the list constructors, `∣`, `%`, comparisons and recursion on `multiples`. Your statement may use `∀` (bounded, `∀ x ∈ ys, …`), `∈`, `∣`, `<`, `≤`, `∧`, `∨`, `¬`, `→`, `↔` and numerals, and no other definition. Other arithmetic (`+`, `-`, `*`, `/`, `^`, and `%` in the statement) is refused: being a multiple of 3 is said by `3 ∣ x`, and the definition may test `x % 3 = 0` instead. A `helpers` region is there for lemmas of your own.

Mutation: the statement is decided on hidden lists of type `List Nat`, so it must be decidable on a concrete list (bounded quantifiers only). Axioms: the standard list. Tactic policy: the CP2 policy, as in the primary item.

## What the grader checks

The same checks as the primary item, `../README.md` "What the grader checks", for `Multiples.lean` and `VERDICTS.toml`: locked statements, hidden `#guard` checks on your `multiples`, no `sorry`, standard axioms, mutation, vocabulary, a hidden witness for `multiples_none`, the verdict with its evidence, the CP2 tactic policy and the banned constructs. Run it with `./prove check --checkpoint 2 --twin`, or `./prove check CP2-spec-twin` for this item alone. The same honest wording applies: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake; the tactic policy and the banned constructs are honour-system level on your machine; the sandboxed rung is planned, not in force.

Once the item is finished and committed, compare your verdict with `solutions/checkpoints/CP2-after-12/spec/twin/VERDICTS.toml`.

Done when: the checkpoint check, with `--twin`, prints "goal met: pass" for `Multiples.lean` and "goal met" for `VERDICTS.toml`.
