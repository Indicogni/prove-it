---
id: 44-gate-twin
tier: gate
minutes: 90
lesson: 44-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 44 twin: a tactic for list appends

## Requirement

A log service assembles batches of event codes (lists of natural numbers) from smaller batches, single events and empty batches, and keeps proving that two ways of assembling agree: `head ++ ([] ++ [e] ++ tail) ++ [] = head ++ [e] ++ tail`. Write the tactic that proves them.

`append_norm` closes every equation between two lists of type `List Nat` built with `++` from `[]`, one-element lists `[a]` and atoms, whenever the two sides are equal after regrouping the appends and dropping every `[]`. An atom is any other term of type `List Nat`: a variable `xs`, an application `f a`, `xs.reverse`. The element `a` of `[a]` is any term of type `Nat`. Two atoms, or two elements, count as the same when Lean's definitional check (`isDefEq`) identifies them; an append hidden behind a definition's name is one atom. On any other goal, an equation whose sides differ or a goal that is not such an equation, `append_norm` fails with a message that shows the goal.

Its proofs may use only the standard axioms. It is meant to build its proof term itself, not to run another tactic or the procedure behind one. The grader enforces a list of names: tactic and term quotations, `macro`, `evalTactic` and its relatives (`evalTacticAt`, `evalTacticSeq`), the syntax builders `Syntax.node` and `mkNode`, and the entry points of `omega`, `simp`, `decide` and `grind` that the course found. A name list cannot be complete, and the grader does not inspect which library procedures your proof term was built by; a solution that runs another tactic through a name not on the list is outside the rules even if it passes. Reflection, as in lesson 44-04, is the intended design: read each side as a `ListTerm`, compute a normal form for both, and finish with a soundness theorem you prove. A proof assembled from rewriting lemmas is allowed too.

The file supplies `ListTerm`, what it stands for, and five locked statements to prove with your tactic. You write the normal form, its soundness theorem and the reifier (`helpers`), the tactic (`s1`), and one call of it in each theorem.

## Required interface

| File | Namespace | Name | Type or statement | You |
|---|---|---|---|---|
| `AppendNorm.lean` | `AppendNorm` | `ListTerm` | `inductive`: `atom (i : Nat)`, `single (j : Nat)`, `nil`, `app (a b : ListTerm)`, deriving `Repr`, `ToExpr`, `DecidableEq` | read |
| `AppendNorm.lean` | `AppendNorm` | `ListTerm.denote` | `(ρ : List (List Nat)) (σ : List Nat) : ListTerm → List Nat`: atom `i` is `ρ.getD i []`, `single j` is `[σ.getD j 0]`, `nil` is `[]`, `app` is `++` | read |
| `AppendNorm.lean` | `AppendNorm` | your helpers | `def` and `theorem` only, in region `helpers` | write |
| `AppendNorm.lean` | `AppendNorm` | `append_norm` | `elab "append_norm" : tactic`, in region `s1` (it ships as `-- GAP`) | write |
| `AppendNorm.lean` | `AppendNorm` | `t1` | `(xs ys zs : List Nat) : xs ++ (ys ++ zs) = xs ++ ys ++ zs` | prove with `append_norm` |
| `AppendNorm.lean` | `AppendNorm` | `t2` | `(xs ys : List Nat) : [] ++ xs ++ ([] ++ ys) = xs ++ ys ++ []` | prove with `append_norm` |
| `AppendNorm.lean` | `AppendNorm` | `t3` | `(xs : List Nat) (a b : Nat) : [a] ++ xs ++ [b] = [a] ++ (xs ++ [b])` | prove with `append_norm` |
| `AppendNorm.lean` | `AppendNorm` | `t4` | `(xs ys : List Nat) : xs.reverse ++ (ys ++ xs.reverse) = xs.reverse ++ ys ++ xs.reverse` | prove with `append_norm` |
| `AppendNorm.lean` | `AppendNorm` | `t5` | `(f : Nat → List Nat) (a : Nat) (xs : List Nat) : f a ++ ([] ++ [a] ++ xs) ++ [] = f a ++ [a] ++ xs` | prove with `append_norm` |

Imports: `Init` and `Lean`. Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`); `native_decide` is refused.

Tactic and construct policy: what the course has introduced by lesson 44-05 on both Mastery paths, and any Lean API name you find, since finding the functions a tactic needs is part of writing one from a blank page. Inside your own proofs (the helpers' theorems) the course tactics are yours to use, `simp` included; the ban above is on what `append_norm` runs. `partial` is refused: recurse on constructors, or give a function a `fuel` argument. `split` and `simpa` are on every Mastery path.

Code you can write. The policy has two halves, and they differ. **Names** (functions, lemmas, types such as `isDefEq`, `List.mergeSort` or `Nat.add_comm`) are free: any Lean API name you find is allowed. **Syntax** (the shapes of code: loops, indexing, the forms of `do`) follows the course: a form is allowed only if every Mastery path has met it by lesson 44-05, whichever path you took. On every Mastery path you may write `let x ← e`, `if … then … else` (also without `else` inside `do`), `match`, `return` or `pure` inside a `do` block, recursion on constructors, and `throwError m!"…"`. These are refused on every Mastery path, each with its replacement:

- `for x in xs do` and `let mut` (met only on the software branch, 20-01): recurse on a `List` (`| [] => … | x :: rest => …`), or give the function a `fuel` argument.
- `xs[i]` and `xs[i]!` (not met on every route, 09-06 and 21-01): use a `List` and `match`, or `xs.getD i d`.
- `unless c do …` (not part of the course): write `if !(c) then …`.
- `let some y := e | alt` (not part of the course): write `match e with | some y => … | none => alt`.
- `return x` outside a `do` block (not part of the course): write `pure x`.
- `throwError "plain text"` (a plain string is not a message here): write `throwError m!"plain text"`.

The grader names the form it refused and the line, so a refusal costs one edit.

## What the grader checks

`./prove check --gate 44 --twin` grades `AppendNorm.lean`. A pass means your proofs were checked by the kernel against the locked statement, and in detail:

- The five theorems are locked and the supplied definitions stay unchanged. Your regions are `helpers`, `s1` and the GAPs `g1` to `g5`.
- No `sorry` remains, and every proof stays within the standard axioms. A tactic that admits a goal it cannot prove leaves a `sorry` in that proof.
- The names listed in the requirement are refused in your regions, by name; other ways to run a tactic are not detected (`DECISIONS/open-44-deny-namespaces.md`).
- The hidden checks: a suite of theorems the file does not state, appended to a copy of your file, each proved by `append_norm`. They cover regrouping, `[]` nested on both sides, a goal made of `[]` alone, atoms repeated on both sides, atoms that are `xs.reverse`, one-element lists that repeat or hold an application, eight atoms grouped two ways, and goals whose variables were introduced by `intro`. Each resulting proof must pass the axiom check too.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions; `elab` is allowed because this is a metaprogramming item.

How much to trust a pass. Your elaborator runs while the file is checked: the grader elaborates your file and the hidden suite with your code in it, and what your tactic does on the goals the suite contains is the evidence, no more. A pass says that every goal in the file and in the hidden suite was closed by a proof term the kernel checked against its statement, within the standard axioms. It does not say that `append_norm` succeeds on every equal pair of lists, or that it never fails with a wrong message; the paper item asks you to argue the first. The statement lock, the axiom list and the kernel replay are hard to fake. The construct policy and the banned-construct check are honour-system level for a learner who owns the files, and local runs are not a sandbox: elaborating a Lean file runs code (lesson 41-05).

## A mathematician's reading

Lists of pieces form the free monoid on the pieces, with `++` as its operation and `[]` as its unit: no relation holds in it except associativity and the unit laws, and the list of pieces with every `[]` dropped is a canonical representative of each element. Once the atoms have values, joining the pieces is a monoid homomorphism into `(List Nat, ++, [])`. Unlike the gate's sums, the operation does not commute, so the normal form keeps the order of the pieces instead of sorting them.

The paper item for this twin is `PAPER.md` in this folder; its rubric is "44-gate-twin paper rubric" in `chapters/44-writing-tactics/HINTS.md`. Take the twin at least a day after the gate.

Done when: `./prove check --gate 44 --twin` prints "goal met: pass".
