---
id: 44-gate
tier: gate
minutes: 90
lesson: 44-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 44: a tactic for sums of natural numbers

## Requirement

A billing service keeps proving small facts such as `base + 2 + extra + 3 = extra + (base + 5)`: the same amounts, added in another order, with the fixed fees added up. Write the tactic that proves them.

`sum_norm` closes every equation between two sums of natural numbers built with `+` from numerals and atoms, whenever the two sides are equal after reordering the atoms and adding up the numerals. An atom is any term of type `Nat` that is neither a sum nor a numeral: a variable `x`, an application `f a`, a product `x * y`. Two atoms count as the same when Lean's definitional check (`isDefEq`) identifies them; a sum hidden behind a definition's name is one atom. On any other goal, an equation whose sides differ or a goal that is not such an equation, `sum_norm` fails with a message that shows the goal.

Its proofs may use only the standard axioms. It is meant to build its proof term itself, not to run another tactic or the procedure behind one. The grader enforces a list of names: tactic and term quotations, `macro`, `evalTactic` and its relatives (`evalTacticAt`, `evalTacticSeq`), the syntax builders `Syntax.node` and `mkNode`, and the entry points of `omega`, `simp`, `decide` and `grind` that the course found. A name list cannot be complete, and the grader does not inspect which library procedures your proof term was built by; a solution that runs another tactic through a name not on the list is outside the rules even if it passes. Reflection, as in lesson 44-04, is the intended design: read each side as a `SumTerm`, compute a normal form for both, and finish with a soundness theorem you prove. A proof assembled from rewriting lemmas is allowed too.

The file supplies `SumTerm`, what a `SumTerm` stands for, and five locked statements to prove with your tactic. You write everything else: the normal form, its soundness theorem and the reifier in the `helpers` region, the tactic in region `s1`, and one call of it in each of the five theorems.

## Required interface

| File | Namespace | Name | Type or statement | You |
|---|---|---|---|---|
| `SumNorm.lean` | `SumNorm` | `SumTerm` | `inductive`: `atom (i : Nat)`, `num (n : Nat)`, `add (a b : SumTerm)`, deriving `Repr`, `ToExpr` | read |
| `SumNorm.lean` | `SumNorm` | `SumTerm.denote` | `(ρ : List Nat) : SumTerm → Nat`: atom `i` is `ρ.getD i 0`, `num n` is `n`, `add` is `+` | read |
| `SumNorm.lean` | `SumNorm` | your helpers | `def` and `theorem` only, in region `helpers` | write |
| `SumNorm.lean` | `SumNorm` | `sum_norm` | `elab "sum_norm" : tactic`, in region `s1` (it ships as `-- GAP`) | write |
| `SumNorm.lean` | `SumNorm` | `t1` | `(x y : Nat) : x + 2 + y + 3 = y + (x + 5)` | prove with `sum_norm` |
| `SumNorm.lean` | `SumNorm` | `t2` | `(x : Nat) : x + x + 1 = 1 + x + x` | prove with `sum_norm` |
| `SumNorm.lean` | `SumNorm` | `t3` | `2 + 3 = 5` | prove with `sum_norm` |
| `SumNorm.lean` | `SumNorm` | `t4` | `(f : Nat → Nat) (a b : Nat) : f a + (b + f a) + 0 = b + f a + f a` | prove with `sum_norm` |
| `SumNorm.lean` | `SumNorm` | `t5` | `(x y z : Nat) : x + (y + (z + 4)) = 1 + z + 3 + y + x` | prove with `sum_norm` |

Imports: `Init` and `Lean`. Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`); `native_decide` is refused.

Tactic and construct policy: what the course has introduced by lesson 44-05 on both Mastery paths, and any Lean API name you find, since finding the functions a tactic needs is part of writing one from a blank page. Inside your own proofs (the helpers' theorems) the course tactics are yours to use, `omega` and `simp` included; the ban above is on what `sum_norm` runs. `partial` is refused: recurse on constructors, or give a function a `fuel` argument. `split` and `simpa` are on every Mastery path.

Code you can write. The policy has two halves, and they differ. **Names** (functions, lemmas, types such as `isDefEq`, `List.mergeSort` or `Nat.add_comm`) are free: any Lean API name you find is allowed. **Syntax** (the shapes of code: loops, indexing, the forms of `do`) follows the course: a form is allowed only if every Mastery path has met it by lesson 44-05, whichever path you took. On every Mastery path you may write `let x ← e`, `if … then … else` (also without `else` inside `do`), `match`, `return` or `pure` inside a `do` block, recursion on constructors, and `throwError m!"…"`. These are refused on every Mastery path, each with its replacement:

- `for x in xs do` and `let mut` (met only on the software branch, 20-01): recurse on a `List` (`| [] => … | x :: rest => …`), or give the function a `fuel` argument.
- `xs[i]` and `xs[i]!` (not met on every route, 09-06 and 21-01): use a `List` and `match`, or `xs.getD i d`.
- `unless c do …` (not part of the course): write `if !(c) then …`.
- `let some y := e | alt` (not part of the course): write `match e with | some y => … | none => alt`.
- `return x` outside a `do` block (not part of the course): write `pure x`.
- `throwError "plain text"` (a plain string is not a message here): write `throwError m!"plain text"`.

The grader names the form it refused and the line, so a refusal costs one edit.

## What the grader checks

`./prove check --gate 44` grades `SumNorm.lean`. A pass means your proofs were checked by the kernel against the locked statement, and in detail:

- The five theorems are locked and the supplied definitions stay unchanged. Your regions are `helpers`, `s1` and the GAPs `g1` to `g5`.
- No `sorry` remains, and every proof stays within the standard axioms. A tactic that admits a goal it cannot prove leaves a `sorry` in that proof.
- The names listed in the requirement are refused in your regions, by name; other ways to run a tactic are not detected (`DECISIONS/open-44-deny-namespaces.md`).
- The hidden checks: a suite of theorems the file does not state, appended to a copy of your file, each proved by `sum_norm`. They cover numerals alone, a zero next to an atom, atoms repeated on both sides, atoms that are applications or products, deep nesting on both sides, numerals split differently on the two sides, a sum of eight atoms, and goals whose variables were introduced by `intro`. Each resulting proof must pass the axiom check too.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions; `elab` is allowed because this is a metaprogramming item.

How much to trust a pass. Your elaborator runs while the file is checked: the grader elaborates your file and the hidden suite with your code in it, and what your tactic does on the goals the suite contains is the evidence, no more. A pass says that every goal in the file and in the hidden suite was closed by a proof term the kernel checked against its statement, within the standard axioms. It does not say that `sum_norm` succeeds on every equal pair of sums, or that it never fails with a wrong message; the paper item asks you to argue the first. The statement lock, the axiom list and the kernel replay are hard to fake. The construct policy and the banned-construct check are honour-system level for a learner who owns the files, and local runs are not a sandbox: elaborating a Lean file runs code (lesson 41-05).

The paper item for this gate is `PAPER.md`; its rubric is "44-gate paper rubric" in `chapters/44-writing-tactics/HINTS.md`. If the gate fails, read which check and which theorem the report names; a failed hidden check names a lesson to revisit. Retake on the twin (`./prove check --gate 44 --twin`) after at least a day.

## A mathematician's reading

A sum of numerals and atoms is an element of ℕ × M, where M is the free commutative monoid on the atoms: the numeral part in ℕ, and the multiset of atoms in M. A sorted list of atom indices is a canonical representative of a multiset, so the normal form names each element once. Once the atoms have values, `denote` is a homomorphism of monoids into (ℕ, +), and the merge lemma of `PAPER.md` says that merging two lists is the operation of M, carried through `denote` to a sum. Soundness is the homomorphism property; completeness is the statement that equal elements have equal representatives.

Further reading, after the gate: Samuel Boutin, "Using reflection to build efficient and certified decision procedures" (TACS 1997, LNCS 1281), an early and influential account of reflection for certified decision procedures in Coq (the `ring` tactic).

Done when: `./prove check --gate 44` prints "goal met: pass".
