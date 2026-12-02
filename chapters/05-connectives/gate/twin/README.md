---
id: 05-gate-twin
tier: twin
minutes: 40
lesson: 05-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 05 twin: denied requests

## Requirement

A cluster-management service has four roles and four actions, and a rule table says which role
may do which action. The table changes from release to release, so the laws here take it as a
parameter, `allowed : Role → Action → Prop`: each law holds for every table. For one role `r`
and two actions `a` and `b`, prove the five de Morgan statements about the permissions "`r` may
do `a`" and "`r` may do `b`". If neither action is allowed, then `a` is denied and `b` is denied,
and the converse holds too; together they make an "if and only if". If one of the two is denied,
then `r` may not do both. The last law goes the other way: if `r` may not do both, then one of
the two is denied.

The three constructive laws, and the iff built from two of them, follow from the introduction and
elimination moves of lessons 05-01 to 05-04, and their proofs must not use
`Classical.choice`. The
classical law needs a classical principle (excluded middle is enough): knowing that a role may
not do both actions does not say which one is denied. The proof first asks whether `a` is
allowed, with `by_cases` (05-06). Nothing in the file decides `allowed r a` for an unknown table,
so that step rests on the classical axiom `Classical.choice`.

Why a parameter and not the shipped table? For one fixed, finite table you could check every role
and action by hand, and that exhaustive case split proves the classical law with no axiom at all.
A proof about every table cannot look the answer up, which is exactly when a classical principle
is needed. `shippedTable` in the file is today's table; only the hidden checks use it.

Why the gate cares: a proof with no classical step carries more information. A constructive proof
of an "or" with no hypotheses can be evaluated to one of its sides; a classical proof may only
promise that one side holds. The axiom list that `#print axioms` prints is the evidence, and the
grader reads it.

The definitions of `Role`, `Action` and `shippedTable`, the statements, the case structure of the
classical law, the `case` skeleton of the iff and the helper names are supplied. You write the
proof bodies. You never need to look inside `allowed r a`: every proof treats it as an atom.

## Required interface

| File | Namespace | Name | Statement or type | Axioms |
|---|---|---|---|---|
| `AccessRules.lean` | `AccessRules` | `Role`, `Action` | supplied inductive types | |
| `AccessRules.lean` | `AccessRules` | `shippedTable` | `Role → Action → Prop` (supplied; used by the hidden checks only) | |
| `AccessRules.lean` | `AccessRules` | `not_either_split` | `(allowed : Role → Action → Prop) (r : Role) (a b : Action) (h : ¬(allowed r a ∨ allowed r b)) : ¬allowed r a ∧ ¬allowed r b` | constructive |
| `AccessRules.lean` | `AccessRules` | `not_either_join` | `(allowed : Role → Action → Prop) (r : Role) (a b : Action) (h : ¬allowed r a ∧ ¬allowed r b) : ¬(allowed r a ∨ allowed r b)` | constructive |
| `AccessRules.lean` | `AccessRules` | `not_either_iff` | `(allowed : Role → Action → Prop) (r : Role) (a b : Action) : ¬(allowed r a ∨ allowed r b) ↔ ¬allowed r a ∧ ¬allowed r b` (skeleton supplied) | constructive |
| `AccessRules.lean` | `AccessRules` | `not_both_of_one_denied` | `(allowed : Role → Action → Prop) (r : Role) (a b : Action) (h : ¬allowed r a ∨ ¬allowed r b) : ¬(allowed r a ∧ allowed r b)` | constructive |
| `AccessRules.lean` | `AccessRules` | `one_denied_of_not_both` | `(allowed : Role → Action → Prop) (r : Role) (a b : Action) (h : ¬(allowed r a ∧ allowed r b)) : ¬allowed r a ∨ ¬allowed r b` (the `by_cases ha : allowed r a` split is supplied) | standard |

Axioms: "constructive" allows `propext` and `Quot.sound` and refuses `Classical.choice`;
"standard" allows all three.

Witness: the hidden theorem `AccessRules.Hidden.hyps_sat` shows that, in the shipped table, the
hypotheses of the four laws that have one all hold for a viewer asking to deploy a service or
delete the cluster. You do not write it.

Tactic policy: the tactics and constructs of chapters 03 to 05, at lesson 05-06 on every path, as
in the primary gate. No Mathlib tactics (none are available in this core file), and no library
lemma the course has not introduced, such as one that already states a law.

## What the grader checks

`./prove check --gate 05 --twin` grades the file. A pass means the proofs were checked by the
kernel against the locked statement, and in detail:

- Each statement is locked, and the supplied definitions must stay unchanged. Only the proof
  bodies inside the GAP regions are yours.
- No `sorry` remains. The three constructive laws and their iff are held to the constructive
  axiom list, so a proof of one of them by `by_cases` fails, with the theorem and the axiom
  named. The classical law is held to the standard list, which allows `Classical.choice`.
- The tactic policy of lesson 05-06: a tactic, construct or library lemma the course has not
  introduced by then is refused in your regions.
- Hidden checks apply the laws to the shipped table at concrete roles and actions: at an admin,
  who may do both, and at an auditor.
- The witness shows the hypotheses can hold, so no law is true only because its hypothesis is
  impossible.
- In a gate, `axiom`, `set_option`, `macro` and the other constructs of AUTHORING §7.9 are refused
  in your regions.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level for a learner who owns the files. Local runs are not a sandbox: elaborating a Lean file runs
code. The course plans a sandboxed rung, `lake comparator`, through `./prove check --sandbox` and a
CI job; both are still being brought up, and until they land no sandboxed verdict is in force
(lesson 12-05).

The paper item is `PAPER.md` in this folder; its rubric is "05-gate-twin paper rubric" in
`chapters/05-connectives/HINTS.md`.

Done when: `./prove check --gate 05 --twin` prints "goal met: pass".
