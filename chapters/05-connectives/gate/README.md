---
id: 05-gate
tier: gate
minutes: 40
lesson: 05-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 05: the de Morgan family

## Requirement

De Morgan's laws say how "not" moves across "or" and "and". For two propositions `p`
and `q` there are five statements to prove. "Not (p or q)" gives "not p and not q", and the
converse holds too; together they make an "if and only if". "Not p or not q" gives "not (p and
q)". The last law goes the other way: "not (p and q)" gives "not p or not q".

The three constructive laws, and the "if and only if" built from two of them, follow from the
introduction and elimination moves of lessons 05-01 to 05-04: take hypotheses apart, split goals,
and find the clash. Their proofs must use no axiom at all. The classical law cannot be proved
that way: it needs a classical principle (excluded middle is enough). Knowing that `p` and `q`
do not both hold does not tell you which one fails, so the proof first asks whether `p` holds,
with `by_cases` (05-06). For an arbitrary proposition that step rests on the axiom
`Classical.choice`.

Why the gate cares about the difference: a proof that uses no classical step carries more
information. A constructive proof of `p ∨ q` with no hypotheses can be evaluated to one of its
sides; a classical one may only promise that one of them holds. The axiom list that
`#print axioms` prints is the evidence for which kind of proof you wrote, and the grader reads it.

This is a stage I gate: the statements, the case structure of the classical law, the `case` skeleton
of the third law and the helper names are supplied. You write the proof bodies.

## Required interface

| File | Namespace | Name | Statement | Axioms |
|---|---|---|---|---|
| `DeMorgan.lean` | `DeMorgan` | `not_or_split` | `(p q : Prop) (h : ¬(p ∨ q)) : ¬p ∧ ¬q` | none |
| `DeMorgan.lean` | `DeMorgan` | `not_or_join` | `(p q : Prop) (h : ¬p ∧ ¬q) : ¬(p ∨ q)` | none |
| `DeMorgan.lean` | `DeMorgan` | `not_or_iff` | `(p q : Prop) : ¬(p ∨ q) ↔ ¬p ∧ ¬q` (skeleton supplied; use the two theorems above) | none |
| `DeMorgan.lean` | `DeMorgan` | `not_and_of_not_or_not` | `(p q : Prop) (h : ¬p ∨ ¬q) : ¬(p ∧ q)` | none |
| `DeMorgan.lean` | `DeMorgan` | `not_or_not_of_not_and` | `(p q : Prop) (h : ¬(p ∧ q)) : ¬p ∨ ¬q` (the `by_cases hp : p` split is supplied) | standard |

Witness: the hidden theorem `DeMorgan.Hidden.hyps_sat` shows that the hypotheses of the four
laws that have one can all hold at once (take `p` and `q` both `False`). You do not write it.

Tactic policy: the tactics and constructs of chapters 03 to 05, at lesson 05-06 on every path,
for example `intro`, `apply`, `exact`, `constructor`, `obtain`, `rcases`, `cases`, `left`,
`right`, `exfalso`, `contradiction`, `case`, `next`, `by_cases`, and the terms `Or.inl`, `Or.inr`,
`absurd`, `nomatch`, `.mp` and `.mpr`. No Mathlib tactics (none are available in this core file),
and no library lemma that already states one of the laws (see "Not refused yet" below). The
classical law is the only place where `by_cases` belongs.

## What the grader checks

`./prove check --gate 05` grades the file. A pass means the proofs were checked by the kernel
against the locked statement, and in detail:

- Each statement is locked: the five theorems must exist with exactly the statements above.
  Only the proof bodies inside the GAP regions are yours.
- No `sorry` remains, and every theorem's axioms are within the standard list, which allows
  `Classical.choice` for the classical law.
- A hidden check confirms that the three constructive laws and their iff use no axiom at all. A
  proof of one of them by `by_cases` or `Classical.byContradiction` builds, and still fails
  here, with the theorem named.
- Hidden checks apply the laws at concrete propositions about numbers (for example `2 ∣ 3`),
  not only at the variables `p` and `q`.
- The witness shows the hypotheses can hold, so no law is true only because its hypothesis is
  impossible.
- In a gate, `axiom`, `set_option`, `macro` and the other constructs of AUTHORING §7.9 are refused
  in your regions.

Not refused yet: the grader does not yet refuse library lemmas that already state a de Morgan
law; such a proof passes but practises nothing, and the twin and the paper item will expose it.
The course has asked for the grader to refuse them (`DECISIONS/open-05-library-constants.md`).

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files, because you can edit anything on your machine. Local runs
are not a sandbox: elaborating a Lean file runs code. The sandboxed verdict needs a Linux host
with unprivileged user namespaces; otherwise it comes from CI.

The paper item for this gate is `PAPER.md`; its rubric is "05-gate paper rubric" in
`chapters/05-connectives/HINTS.md`. If the gate fails, read which check and which theorem the
report names; for most checks it also names a lesson to revisit. Retake on the twin
(`./prove check --gate 05 --twin`) after at least a day.

Done when: `./prove check --gate 05` prints "goal met: pass".
