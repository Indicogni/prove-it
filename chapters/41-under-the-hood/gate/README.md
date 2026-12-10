---
id: 41-gate
tier: gate
minutes: 75
lesson: 41-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 41: the integers as classes of pairs, and a trust audit

## Requirement

**Part A, build the integers.** Lean's natural numbers have no negatives, but a pair `(a, b)` of natural numbers can stand for the difference `a − b`: `(5, 2)` and `(4, 1)` both stand for 3, and `(0, 2)` stands for −2. Many pairs stand for one integer, so an integer is a whole class of pairs, a value of a quotient type (lesson 41-00, or 32-05 on the mathematics path).

1. Write `IntRel x y` (region `s1`): the pairs `x` and `y` stand for the same integer.
2. Prove that it is an equivalence, and prove the kill theorems below it: the instances and refutations that pin it down, and `add_respects`, which says that adding pairs part by part respects it.
3. Write `add` on classes with `Quotient.lift₂` (region `s2`): add the pairs part by part, then take the class. Write `neg` with `Quotient.lift` (region `s3`): swap the two parts, then take the class.
4. In the `helpers` region at the end of the file, state and prove the six theorems of the table's last rows, under those names and with those explicit arguments. The file does not state them; you do. The hidden checks use each one as the table describes it, so a weaker statement under the right name fails them.

No proof may use `Classical.choice`.

**Part B, audit a project.** `audit/Meter.lean` and `audit/Tariff.lean` are a small project the course wrote. Skim each `.lean` file for code that runs while Lean reads it (macros, `#eval`, `initialize`); then, in the dev container or a codespace, run the commands before you read the proofs closely. Start with `./prove axioms` on each file. For each theorem named in `ANSWERS.toml`, write its footprint category: the most serious row of this table that its axiom list matches, read from top to bottom.

| Category | The axiom list contains |
|---|---|
| `sorry` | `sorryAx` |
| `declared` | an axiom the project's own files declare |
| `compiler` | an axiom whose name contains `native_decide` |
| `classical` | `Classical.choice` |
| `constructive` | only `propext` or `Quot.sound`, at least one of them |
| `none` | nothing: the list is empty |

Stage IV: the file supplies the interface (the quotient's plumbing, the types of the three definitions) and the kill theorems that grade your relation; you write the three definitions, the six statements about them, and every proof.

## Required interface

| File | Namespace | Name | Type or statement | You |
|---|---|---|---|---|
| `IntQuot.lean` | `IntQuot` | `IntRel` | `(x y : Nat × Nat) : Prop`; you write this | write the body (`s1`) |
| `IntQuot.lean` | `IntQuot` | `intRel_equiv` | `Equivalence IntRel` | prove |
| `IntQuot.lean` | `IntQuot` | `intSetoid`, `MyInt`, `mk`, `zero`, `one` | the setoid, the quotient type, the class of a pair, `mk (0, 0)`, `mk (1, 0)` | read |
| `IntQuot.lean` | `IntQuot` | `rel_ref`, `rel_family` | `IntRel (5, 2) (4, 1)`; `∀ a b k : Nat, IntRel (a, b) (a + k, b + k)` | prove (kill) |
| `IntQuot.lean` | `IntQuot` | `kill_sum`, `kill_trunc`, `kill_family` | `¬ IntRel (2, 0) (0, 2)`; `¬ IntRel (0, 1) (0, 2)`; `∀ a : Nat, ¬ IntRel (a + 1, 0) (0, 0)` | prove (kill) |
| `IntQuot.lean` | `IntQuot` | `add_respects` | `(a₁ b₁ a₂ b₂ : Nat × Nat) (ha : IntRel a₁ a₂) (hb : IntRel b₁ b₂) : IntRel (a₁.1 + b₁.1, a₁.2 + b₁.2) (a₂.1 + b₂.1, a₂.2 + b₂.2)`, the arguments in the order of `Quotient.lift₂`'s obligation | prove (kill) |
| `IntQuot.lean` | `IntQuot` | `add` | `MyInt → MyInt → MyInt` | write the body (`s2`) |
| `IntQuot.lean` | `IntQuot` | `neg` | `MyInt → MyInt` | write the body (`s3`) |
| `IntQuot.lean` | `IntQuot` | `add_mk` | arguments `a b : Nat × Nat`: `add` on the classes of `a` and `b` is the class of their part-by-part sum | state and prove (`helpers`) |
| `IntQuot.lean` | `IntQuot` | `neg_mk` | argument `a : Nat × Nat`: `neg` on the class of `a` is the class of `a` with its parts swapped | state and prove (`helpers`) |
| `IntQuot.lean` | `IntQuot` | `add_comm` | arguments `x y : MyInt`: adding `x` to `y` gives the same integer as adding `y` to `x` | state and prove (`helpers`) |
| `IntQuot.lean` | `IntQuot` | `add_zero` | argument `x : MyInt`: adding `zero` to `x`, on the right, gives `x` | state and prove (`helpers`) |
| `IntQuot.lean` | `IntQuot` | `add_neg` | argument `x : MyInt`: `x` plus `neg x` is `zero` | state and prove (`helpers`) |
| `IntQuot.lean` | `IntQuot` | `zero_ne_one` | no arguments: `zero` and `one` are different integers | state and prove (`helpers`) |
| `ANSWERS.toml` | | `[fee_zero]` … `[table_le_fifty]` | `answer = "<category>"` | write |

Your lemmas go in the `helpers` region too, above the six statements that use them.

Vocabulary: the body of `IntRel` may use `x.1`, `x.2`, `y.1`, `y.2`, numerals, arithmetic, `=`, `≤` and the logic of chapters 03 to 06. The bodies of `add` and `neg` may use `Quotient.lift₂` or `Quotient.lift`, `Quotient.mk`, `intSetoid`, `mk`, pairs and their parts; the proof of an obligation may use anything the tactic policy allows.

Axioms: `propext` and `Quot.sound` only. `Classical.choice` is refused: a definition that picks an arbitrary member of a class needs it, while one written with `Quotient.lift` or `Quotient.lift₂`, including one that computes a canonical form of the pair first, does not.

Tactic policy: what the course has introduced by lesson 41-05 on both Mastery paths, for example `constructor`, `intro`, `unfold … at`, `show`, `omega`, `have`, `rfl`, `induction x using Quotient.ind with`, `apply Quotient.sound` and `Quotient.exact`. `split` and `simpa` are allowed too: every Mastery path has met them (09-01 and 10-05, or 33-01 and 30-05 in the math package).

## What the grader checks

`./prove check --gate 41` grades `IntQuot.lean` and `ANSWERS.toml` together. A pass means your proofs were checked by the kernel against the locked statements, and in detail:

- The seven kill theorems are locked, and the supplied definitions stay unchanged. Your regions are `s1` to `s3`, `helpers` and the GAPs.
- No `sorry` remains, and every proof stays within `propext` and `Quot.sound`.
- The kills: a relation that is always true fails `kill_sum`, one that is always false fails `rel_ref`, truncated subtraction fails `kill_trunc`, and a relation that calls too many pairs equal fails `kill_family`.
- Vocabulary: your three definitions use only the names listed above.
- Hidden checks read each of your six statements: each must say exactly what its table row says, for every argument. They then compute sums and negations of concrete classes through your theorems, and a hidden witness applies `add_respects` to related pairs that are not equal.
- Each answer matches the protected answer. A wrong entry names the theorem and the lesson to revisit, never the answer.
- In a gate, `axiom`, `set_option`, `native_decide` and the other constructs of AUTHORING §7.9 are refused in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system level for a learner who owns the files, because you can edit anything on your machine. Local runs are not a sandbox: elaborating a Lean file runs code. `./prove check --gate 41 --sandbox` also runs every file that passed through `lake comparator` in a sandbox. That works only on a Linux host where `bwrap` can run (unprivileged user namespaces, or a setuid-root `bwrap`), not inside the dev container or Codespaces (`./prove doctor` says whether yours has it); elsewhere the sandboxed verdict comes from CI (lesson 41-05).

The paper item for this gate is `PAPER.md`; its rubric is "41-gate paper rubric" in `chapters/41-under-the-hood/HINTS.md`. If the gate fails, read which check and which theorem the report names; for most checks it also names a lesson to revisit. Retake on the twin (`./prove check --gate 41 --twin`) after at least a day.

Done when: `./prove check --gate 41` prints "goal met: pass" for `IntQuot.lean` and "goal met: every answer matches the protected answers (6 questions)" for `ANSWERS.toml`.
