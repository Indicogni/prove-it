---
id: 08-gate-twin
tier: twin
minutes: 45
lesson: 08-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 08 twin: the repeated-addition loop

## Requirement

`times b n` is `b` added to itself `n` times, defined the way the mathematics reads it:
`times b 0` is 0, and `times b (n + 1)` is `times b n + b`. A loop computes the same number
another way. `timesAcc b n acc` keeps a running sum, the accumulator `acc`, and adds `b` to it
once per step down to zero. Prove that the loop from any accumulator gives `times b n` plus that
accumulator, and that the loop started at 0 computes `times b n`.

A tree here is `Tree.leaf`, or `Tree.node v l r`, a node with a number `v` and two subtrees.
`graft` grows a tree: every leaf becomes a node with value 0 and two leaves, and every node keeps
its value. Prove that grafting doubles the number of leaves.

This is a stage II gate: the definitions and the statements are supplied, nothing else. You
decide what to induct on, how many hypotheses each case has, and what to keep general. You may
add lemmas of your own in the `helpers` region.

## Required interface

File `chapters/08-induction/gate/twin/MulLoop.lean`, namespace `MulLoop`.

| Kind | Name | Type or statement | Axioms |
|---|---|---|---|
| def | `times` | `(b : Nat) : Nat → Nat` (supplied) | |
| def | `timesAcc` | `(b : Nat) : Nat → Nat → Nat` (supplied) | |
| inductive | `Tree` | `leaf`, `node (v : Nat) (l r : Tree)` (supplied) | |
| def | `leaves` | `Tree → Nat` (supplied) | |
| def | `graft` | `Tree → Tree` (supplied) | |
| theorem | `timesAcc_eq` | `(b n acc : Nat) : timesAcc b n acc = times b n + acc` | standard |
| theorem | `timesAcc_zero` | `(b n : Nat) : timesAcc b n 0 = times b n` | standard |
| theorem | `leaves_graft` | `(t : Tree) : leaves (graft t) = 2 * leaves t` | standard |

"Standard" axioms are `propext`, `Quot.sound` and `Classical.choice`. No locked theorem has a
hypothesis, so this gate has no witness.

**Tactic policy.** As in the primary gate: what the course has introduced by lesson 08-06 on every
path through it. No `fun_induction`, `fun_cases`, `induction … using`, `rw … at`, `rwa`,
`funext`, `simp`, `split` or `grind`. No library lemma the course has not introduced.

## What the grader checks

`./prove check --gate 08 --twin` grades the file, with the same checks as the primary gate: the
kernel against the locked statements, unchanged definitions, no `sorry`, standard axioms, the
tactic policy and the AUTHORING §7.9 bans in your regions. Hidden checks run the loop on concrete
numbers, apply your theorems at an accumulator that is not 0, and apply the leaf count to a
concrete tree; they add no strength beyond the statement lock and exist so that a failure names
the lesson to revisit. The trust notes of the primary gate's README apply here too.

The paper item is `PAPER.md` in this folder; its rubric is "08-gate-twin paper rubric" in
`chapters/08-induction/HINTS.md`.

Done when: `./prove check --gate 08 --twin` prints "goal met: pass".
