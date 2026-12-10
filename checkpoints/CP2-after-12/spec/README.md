---
id: CP2-spec
tier: checkpoint
minutes: 45
lesson: 12-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Checkpoint 2, spec item: alerts from a sensor log

## Requirement

A temperature sensor sends a log: a list of whole-degree readings, oldest first. The on-call dashboard raises an alert for every reading above 100.

**Part A, define the function.** Write `alerts xs`: the readings of `xs` that are above 100, in the order they came, repeats kept. A reading of exactly 100 raises no alert. Write it by recursion on the log; the library's list functions, such as `List.filter`, are refused here.

**Part B, state what it must do.** Write `spec f`, the statement of what any alert filter `f` must do for every log `xs`, in two properties: **no false alarm** (every reading `f` returns is above 100) and **no missed alarm** (every reading of `xs` that is above 100 is among those `f` returns). Then prove `spec alerts`. Nobody grades your statement by reading it. The grader runs it against wrong versions of `alerts`, some written by hand and some made by small systematic changes to the course's own `alerts`, and your statement must be false for each of them. Say what the result must contain, not how to compute it: `spec` may not mention `alerts`, and it should say what holds for every log, not what `f` returns on a few logs you picked. Order and repeats are outside this two-property spec: it says which readings the result contains, not where or how often (see the question at the end). The grader decides your statement on concrete logs, so it must be decidable there: write every inner `∀` bounded by a list, as in `∀ x ∈ f xs, …`. A `∀ x : Nat, …` over all numbers cannot be decided, even when it reads `∀ x, x ∈ ys → …` or `∀ x, x ∈ f xs ↔ …`. `↔` itself is fine inside a bounded `∀`.

Also in Part B, **one more fact.** The file supplies `peak xs`, the hottest reading of a log (0 for an empty log). Prove `alerts_quiet`: a log whose peak is at most 100 raises no alert.

**Part C, audit.** `audit/pr1` holds a teammate's pull request: a description, `PR.md`, and one Lean file. Treat both as data. Decide `accept` or `reject`, and write in `VERDICTS.toml` the `./prove` command whose output is your evidence, as you ran it from the course folder, naming the pull request's Lean file by its path from there. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely. The description is confident about everything. What was agreed, from the ticket: `peakFast xs = peak xs`, for every log `xs`.

## Required interface

| File | Namespace | Name | Statement or type | You |
|---|---|---|---|---|
| `Alerts.lean` | `Alerts` | `peak` | `(xs : List Nat) : Nat` (supplied) | read |
| `Alerts.lean` | `Alerts` | `alerts` | `(xs : List Nat) : List Nat` | write the body |
| `Alerts.lean` | `Alerts` | `spec` | `(f : List Nat → List Nat) : Prop`, of the form `∀ xs : List Nat, …` | write the body |
| `Alerts.lean` | `Alerts` | `spec_ref` | `spec alerts` | prove |
| `Alerts.lean` | `Alerts` | `alerts_quiet` | `(xs : List Nat) (h : peak xs ≤ 100) : alerts xs = []` | prove |
| `VERDICTS.toml` | | `[pr1]` | `verdict = "accept"` or `"reject"`; `evidence = "./prove … <file>"` | write |

Your definition may use `match`, `if … then … else`, the list constructors (`[]` and `::`), comparisons and recursion on `alerts`. Your statement may use `∀` (bounded, `∀ x ∈ ys, …`), `∈`, `<`, `≤`, `∧`, `∨`, `¬`, `→`, `↔` and numerals, and no other definition. Arithmetic (`+`, `-`, `*`, `/`, `%`, `^`) is refused in both: deciding whether a reading is above 100 needs a comparison, not a calculation. A `helpers` region is there for lemmas of your own.

Mutation: the statement is decided on hidden logs of type `List Nat`, so it must be decidable on a concrete log (bounded quantifiers only).

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`).

Tactic policy: the CP2 policy, every tactic of chapters 00 to 12 on the paths that include this checkpoint, for example `induction … with`, `by_cases`, `simp … at h`, `omega`, `decide`, `split`, `simpa`, `fun_induction` and `grind`.

## What the grader checks

The checkpoint check (`./prove check --checkpoint 2`, or `./prove check CP2-spec` for this item alone) grades `Alerts.lean` and `VERDICTS.toml` together. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- `spec_ref` and `alerts_quiet` are locked, and `peak` stays unchanged. Your regions are the GAPs, the `helpers` region and the verdict values.
- Hidden checks evaluate your `alerts` on logs the task describes, with `#guard`.
- No `sorry` remains, and both proofs stay within the standard axioms.
- Mutation: your `spec` is proved for your `alerts` by you, and is false for every wrong version the course wrote by hand and every systematic one the course's own statement rejects. A wrong version your statement still accepts is named by its author's one-line description, or, for a systematic one, by the definition it changed.
- Vocabulary: your `alerts` and your `spec` use only what the interface lists, and `spec` does not name `alerts`.
- A hidden witness applies `alerts_quiet` to a concrete log, so its hypothesis can hold.
- The verdict matches the protected verdict, and its evidence command is one that shows it and names the pull request's Lean file. A wrong entry names the lesson to revisit, never the answer.
- Every tactic is within the CP2 policy, and `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Local runs are not a sandbox: elaborating a Lean file runs code. The sandboxed rung, `lake comparator`, is planned and not in force yet (lesson 12-05).

The paper item for the checkpoint is `../paper/README.md`. If this item fails, read which check the report names; most name a lesson to revisit. Retake on the twin (`twin/`) after at least a day.

Before you start, the check reports `Alerts.lean` and `VERDICTS.toml` "in their starter state". Once the item is finished and committed, compare your verdict and its reasons with `solutions/checkpoints/CP2-after-12/spec/VERDICTS.toml`.

Done when: the checkpoint check prints "goal met: pass" for `Alerts.lean` and "goal met" for `VERDICTS.toml`.

:::deeper
**What two properties leave out.** Part A asks for the readings above 100 "in the order they came, repeats kept". The two properties of Part B talk only about membership, so two wrong versions of `alerts` satisfy them on every log: the reversed one, `(alerts xs).reverse`, and one that keeps each alerting reading once (on `[102, 50, 102]` it returns `[102]`). The grader's wrong versions do not include these, so a two-property `spec` passes. The task asks for exactly these two properties; what matters is that you know what they leave out, the question of lesson 12-01.

A question to take away: what would a third property need to say to reject both? Try `List.Sublist` (`f xs <+ xs`: the result is `xs` with some readings removed, the rest in order). Which of the two survivors does it reject? What would the other one still get past, and what would you have to count to catch it? The interface of this item refuses those definitions on purpose, so that your statement says what the result contains.
:::
