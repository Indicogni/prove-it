---
id: 40-gate
tier: gate
minutes: 75
lesson: 40-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 40: an evaluator whose terms carry their type

## Requirement

A service reads small expressions from its configuration: numbers, flags, sums, comparisons and choices, such as "if the reading is at most 40 then 3 else 5". `TypedEval.lean` gives the language a type for each term: `Term Ty.num` for an expression whose value is a number, `Term Ty.flag` for one whose value is a flag. A sum of a number and a flag cannot be written, so the evaluator never meets one.

Two words. An **evaluator** is a function that computes the value of an expression. **Constant folding** rewrites an expression before it is evaluated, replacing a part whose value is already known, such as `2 + 3`, by that value, `5`.

In mathematical terms: the terms are built freely from `lit`, `bool`, `add`, `le` and `ite` in two kinds of value, numbers and flags, with no equations between them, so two terms are equal only when they are built the same way. `eval` interprets each term in `Nat` or `Bool`, and a folder sends each term to a term of the same kind. Lesson 40-02's worked example, `Kind.denote` and `Expr` (`examples/TwoKinds.lean`), is a smaller language of the same shape.

1. Write `Term.eval` (region `s1`): the value of a term. A sum adds, `le a b` is `decide (a.eval ≤ b.eval)`, and `ite c a b` is the value of `a` when `c` evaluates to `true`, of `b` otherwise.
2. Write `Term.fold` (region `s2`), a constant folder: a sum whose two sides fold to literals becomes one literal; every other term keeps its constructor and folds its parts. A helper definition that `fold` needs goes in region `s2`, above `fold`, with a plain `--` comment, not a `/-- … -/` doc comment. The reason: a doc comment is not a free-standing note but part of the declaration right after it, and the doc comment above the region (the one that describes `fold`) belongs to the first declaration in the region. A helper with a doc comment of its own puts two doc comments in a row, which Lean refuses as a parse error that lists about forty keywords it expected instead; a helper with no comment silently takes `fold`'s description as its own.
3. Write two statements about any folder `f`, each as a `Prop`. `KeepsValue f` (region `s3`) says that `f` never changes the value of any term, of either type. `TwiceIsOnce f` (region `s4`) says that folding a term a second time changes nothing.
4. Prove that your `fold` satisfies both, and that the folders of two earlier attempts each break one: `keepLeft` drops the right side of every sum, and `padZero` writes each literal `n` as `n + 0`. To refute an equation between terms built from different constructors, such as `lit 1 = add (lit 1) (lit 0)`, use `cases` on it (lesson 40-02): no `match` row fits, so no case is left. `Term` has no decidable equality, so `decide` cannot do this.

Nobody grades your statements by reading them. The grader applies them to every term, so a statement that covers only some terms fails, and it refutes them on the two earlier folders, so a statement that every folder satisfies fails too.

This is a stage IV gate: the file supplies the language and the names; you write every definition and both statements.

## Required interface

| File | Namespace | Name | Type or statement | You |
|---|---|---|---|---|
| `TypedEval.lean` | `TypedEval` | `Ty` | `inductive`: `num`, `flag`, with `DecidableEq` | read |
| `TypedEval.lean` | `TypedEval` | `Ty.denote` | `abbrev`, `Ty → Type`: `num` is `Nat`, `flag` is `Bool` | read |
| `TypedEval.lean` | `TypedEval` | `Term` | `inductive Term : Ty → Type`: `lit`, `bool`, `add`, `le`, `ite` | read |
| `TypedEval.lean` | `TypedEval` | `Term.keepLeft`, `Term.padZero` | `{t : Ty} → Term t → Term t`, the earlier folders | read |
| `TypedEval.lean` | `TypedEval` | `Term.eval` | `{t : Ty} (e : Term t) : t.denote` | write the body (`s1`) |
| `TypedEval.lean` | `TypedEval` | `Term.fold` | `{t : Ty} (e : Term t) : Term t` | write the body (`s2`) |
| `TypedEval.lean` | `TypedEval` | `KeepsValue` | `(f : {t : Ty} → Term t → Term t) : Prop`; you write this | write the body (`s3`) |
| `TypedEval.lean` | `TypedEval` | `TwiceIsOnce` | `(f : {t : Ty} → Term t → Term t) : Prop`; you write this | write the body (`s4`) |
| `TypedEval.lean` | `TypedEval` | `eval_fold` | `KeepsValue @Term.fold` | prove |
| `TypedEval.lean` | `TypedEval` | `fold_fold` | `TwiceIsOnce @Term.fold` | prove |
| `TypedEval.lean` | `TypedEval` | `kills_keepLeft` | `¬ KeepsValue @Term.keepLeft` | prove (kill) |
| `TypedEval.lean` | `TypedEval` | `kills_padZero` | `¬ TwiceIsOnce @Term.padZero` | prove (kill) |

A folder has the type `{t : Ty} → Term t → Term t`: a function that, for every `t`, takes a term of type `t` to a term of type `t`, with `t` in braces so that Lean fills it in from the term. `@Term.fold` is `Term.fold` with that implicit argument left open, so that it can be passed as a folder; plain `Term.fold` would ask Lean to fill `t` in at once. Your lemmas go in the `helpers` region.

Vocabulary: the bodies of your definitions and statements may use `Ty`, `Term` and its constructors, `Term.eval`, `Term.fold`, `Nat`, `Bool`, `match`, `if`, `decide`, arithmetic, `=`, `≤` and the logic of chapters 03 to 06.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`). `native_decide` is refused.

Tactic policy: what the course has introduced by lesson 40-05 on both Mastery paths, for example `intro`, `induction … with`, `cases … with`, `cases h : e` (40-02), `rcases`, `revert`, `<;>`, `simp only`, `simp`, `rw`, `exact`, `absurd`, `decide` and `omega`. `grind` and `try?` are refused in this gate: they close the folder's cases without the dependent case analysis the gate tests. `split` and `simpa` are allowed: every Mastery path has met them (09-01 and 10-05, or 33-01 and 30-05 in the math package). Tactic-mode `match` is not a course tactic.

## What the grader checks

`./prove check --gate 40` grades `TypedEval.lean`. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- The four theorems are locked, and the supplied definitions stay unchanged. Your regions are `s1` to `s4`, `helpers` and the GAPs.
- No `sorry` remains, and every proof stays within the standard axioms.
- Vocabulary: your definitions and statements use only the names listed above.
- The kills: `kills_keepLeft` and `kills_padZero` refute a statement that every folder satisfies; `eval_fold` and `fold_fold` refute one that no folder satisfies.
- Hidden checks evaluate your `eval` on each constructor, run your `fold` on small terms and compare the shape of the result, and apply `KeepsValue` and `TwiceIsOnce` to every term of either type. Hidden witnesses apply both theorems to concrete terms.
- The tactic policy of lesson 40-05, with `grind` and `try?` refused.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Local runs are not a sandbox: elaborating a Lean file runs code. The course plans a sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a CI job; it compares statements the course supplied, so this gate, whose two statements are yours, stays on the checks above even there (lesson 12-05).

The paper item for this gate is `PAPER.md`; its rubric is "40-gate paper rubric" in `chapters/40-dependent-types/HINTS.md`. If the gate fails, read which check and which theorem the report names; for most checks it also names a lesson to revisit. Retake on the twin (`./prove check --gate 40 --twin`) after at least a day.

Further reading, after the gate: a typed expression evaluator is a classic first example of an indexed family. Graham Hutton's "razor", a language of numbers and addition only, is a common starting point for proofs about evaluators and compilers, and James McKinna and Joel Wright's "A type-correct, stack-safe, provably correct expression compiler in Epigram" carries the type index of the terms into a compiler.

Done when: `./prove check --gate 40` prints "goal met: pass".
