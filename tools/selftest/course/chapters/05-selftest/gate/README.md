---
id: 05-gate
tier: gate
minutes: 30
lesson: 05-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

Selftest gate, shaped like Gate 05. It is not course content.

## Requirement

Prove three of the de Morgan laws for propositions `p` and `q` without classical reasoning: from
"not (p or q)" get "not p and not q"; the converse; and from "not p or not q" get "not (p and q)".
Every step uses only introduction and elimination rules, so the axiom list stays within
`propext` and `Quot.sound`. The fourth law, from "not (p and q)" to "not p or not q", needs
excluded middle and is not part of this gate.

## Required interface

| File | Namespace | Name | Statement |
|---|---|---|---|
| `DeMorgan.lean` | `DeMorgan` | `not_or_split` | `(p q : Prop) (h : ¬(p ∨ q)) : ¬p ∧ ¬q` |
| `DeMorgan.lean` | `DeMorgan` | `not_or_join` | `(p q : Prop) (h : ¬p ∧ ¬q) : ¬(p ∨ q)` |
| `DeMorgan.lean` | `DeMorgan` | `not_and_of_not_or_not` | `(p q : Prop) (h : ¬p ∨ ¬q) : ¬(p ∧ q)` |

Tactic policy: the tactics of chapters 03 to 05 (lesson 05-06 on every path).

## What the grader checks

The statements must match the locked ones, the proofs must be checked by the kernel, the axioms
must be within the constructive list, and a hidden fragment applies your theorems at concrete
propositions and proves that the hypotheses can all hold at once. The statement lock, the axiom
list and the kernel check are hard to fake; the tactic policy and the banned-construct check are
honour-system level for a learner who owns the files.

Done when: `./prove check 05-gate` prints "goal met: pass".
