---
id: 40-gate-twin
tier: gate
minutes: 75
lesson: 40-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 40 twin: `zip` and `transpose` for vectors

## Requirement

A sensor rack reports its readings as a grid: one row per sensor, one column per moment. `VecZip.lean` stores a batch as a `Vec α n`, the chapter's vector whose length `n` is part of its type, so a grid of `m` rows of `n` readings is a `Vec (Vec Nat n) m`. `get`, `map`, `replicate` and the lemma `get_replicate` are supplied, with the transposer of an earlier attempt, `spreadFirst`, kept for comparison.

1. Write `Vec.zip` (region `s1`): pair two batches of the same length slot by slot.
2. Write `Vec.unzip` (`s2`): split a batch of pairs into the batch of first parts and the batch of second parts.
3. Write `Vec.zipWith` (`s3`): combine two batches slot by slot with a function `f`.
4. Write `Vec.transpose` (`s4`): turn `m` rows of length `n` into `n` columns of length `m`. A grid with no rows has `n` empty columns.
5. Write `GetTranspose tr` (`s5`): the statement that a transposer `tr` turns rows into columns, for every grid: each column of the result lists, from the first row to the last, the readings the rows hold at that column's position.
6. Prove the four theorems: `unzip_zip` and `get_zip` are stated for you; `get_transpose` says that your `transpose` satisfies your statement, and `kills_spreadFirst` that the earlier transposer does not.

The types leave few ways to be wrong: a `zip` whose result has the wrong length, or pairs a value with one of the wrong type, does not compile. The theorems cover what the types leave open: which value goes in which slot.

This is a stage IV gate: the file supplies the vector and the names; you write every definition and the statement `GetTranspose`.

## Required interface

| File | Namespace | Name | Type or statement | You |
|---|---|---|---|---|
| `VecZip.lean` | `VecZip` | `Vec` | `inductive Vec (α : Type) : Nat → Type`: `nil`, `cons` | read |
| `VecZip.lean` | `VecZip` | `Vec.get`, `Vec.map`, `Vec.replicate`, `get_replicate` | slot `i : Fin n`; apply `f` everywhere; `n` copies; every slot of `replicate n a` is `a` | read, use |
| `VecZip.lean` | `VecZip` | `Vec.spreadFirst` | `{α : Type} {m n : Nat} (rows : Vec (Vec α n) m) : Vec (Vec α m) n`, the earlier transposer | read |
| `VecZip.lean` | `VecZip` | `Vec.zip` | `{α β : Type} {n : Nat} (xs : Vec α n) (ys : Vec β n) : Vec (α × β) n` | write the body (`s1`) |
| `VecZip.lean` | `VecZip` | `Vec.unzip` | `{α β : Type} {n : Nat} (ps : Vec (α × β) n) : Vec α n × Vec β n` | write the body (`s2`) |
| `VecZip.lean` | `VecZip` | `Vec.zipWith` | `{α β γ : Type} {n : Nat} (f : α → β → γ) (xs : Vec α n) (ys : Vec β n) : Vec γ n` | write the body (`s3`) |
| `VecZip.lean` | `VecZip` | `Vec.transpose` | `{α : Type} {m n : Nat} (rows : Vec (Vec α n) m) : Vec (Vec α m) n` | write the body (`s4`) |
| `VecZip.lean` | `VecZip` | `GetTranspose` | `(tr : {m n : Nat} → Vec (Vec Nat n) m → Vec (Vec Nat m) n) : Prop`; you write this | write the body (`s5`) |
| `VecZip.lean` | `VecZip` | `unzip_zip` | `(xs : Vec α n) (ys : Vec β n) : (xs.zip ys).unzip = (xs, ys)` | prove |
| `VecZip.lean` | `VecZip` | `get_zip` | `(xs : Vec α n) (ys : Vec β n) (i : Fin n) : (xs.zip ys).get i = (xs.get i, ys.get i)` | prove |
| `VecZip.lean` | `VecZip` | `get_transpose` | `GetTranspose (@Vec.transpose Nat)` | prove |
| `VecZip.lean` | `VecZip` | `kills_spreadFirst` | `¬ GetTranspose (@Vec.spreadFirst Nat)` | prove (kill) |

`unzip_zip` and `get_zip` also take `{α β : Type} {n : Nat}`; the file states them. Your lemmas go in the `helpers` region; a lemma about `zipWith` is a good first one.

Vocabulary: the bodies of your definitions and of `GetTranspose` may use `Vec` and its constructors, the supplied functions, your own four functions, pairs and `.1`, `.2`, `Fin`, `Nat`, `match`, `=` and the logic of chapters 03 to 06.

Axioms: the standard list (`propext`, `Quot.sound`, `Classical.choice`). `native_decide` is refused.

Tactic policy: what the course has introduced by lesson 40-05 on both Mastery paths, for example `intro`, `induction … with`, `cases … with`, `rcases i with ⟨_ | k, h⟩`, `exact nomatch i`, `simp only`, `rw`, `exact`, `absurd`, `decide` and `omega`. `grind` and `try?` are refused in this gate: they close the cases without the steps on the two batches the gate tests. `split` and `simpa` are allowed: every Mastery path has met them (09-01 and 10-05, or 33-01 and 30-05 in the math package).

## What the grader checks

`./prove check --gate 40 --twin` grades `VecZip.lean`. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- The four theorems are locked, and the supplied definitions stay unchanged. Your regions are `s1` to `s5`, `helpers` and the GAPs.
- No `sorry` remains, and every proof stays within the standard axioms.
- Vocabulary: your definitions and `GetTranspose` use only the names listed above.
- The kills: `kills_spreadFirst` refutes a `GetTranspose` that every transposer satisfies; `get_transpose` refutes one that none satisfies.
- Hidden checks run your four functions on small batches, on a grid of two rows of three and on a square grid, and apply `GetTranspose` to every grid and every slot. Hidden witnesses apply `unzip_zip`, `get_zip` and `get_transpose` to concrete vectors.
- The tactic policy of lesson 40-05, with `grind` and `try?` refused.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Local runs are not a sandbox: elaborating a Lean file runs code. The course plans a sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a CI job; it compares statements the course supplied, so `GetTranspose`, which is yours, stays on the checks above even there (lesson 12-05).

The paper item for the twin is `PAPER.md`; its rubric is "40-gate-twin paper rubric" in `chapters/40-dependent-types/HINTS.md`.

Done when: `./prove check --gate 40 --twin` prints "goal met: pass".
