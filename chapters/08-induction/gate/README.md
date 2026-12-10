---
id: 08-gate
tier: gate
minutes: 45
lesson: 08-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->

# Gate 08: the warehouse ledger

## Requirement

A warehouse keeps a ledger: a list of amounts, one per delivery. `total` adds the list up the way
its definition reads, the first amount plus the total of the rest. The ledger service runs
`totalFast` instead. It walks the list once and keeps a running sum, the accumulator `acc`, in
`totalAcc`. Prove that the fast total from any running sum is the total plus that sum, and that
the service's number, which starts at zero, is the ledger's total.

The warehouse also stores bins on shelves. A shelf is a tree: `Shelf.empty` holds nothing, and
`Shelf.bin c l r` is a bin with `c` units and two smaller shelves below it. A restock round adds
one unit to every bin. Prove that the stock after a round is the stock before it plus the number
of bins.

This is a stage II gate: the definitions and the statements are supplied, nothing else. You
decide what to induct on, how many hypotheses each case has, and what to keep general. You may
add lemmas of your own in the `helpers` region.

## Required interface

File `chapters/08-induction/gate/Ledger.lean`, namespace `Ledger`.

| Kind | Name | Type or statement | Axioms |
|---|---|---|---|
| def | `total` | `List Nat → Nat` (supplied) | |
| def | `totalAcc` | `List Nat → Nat → Nat` (supplied) | |
| def | `totalFast` | `(xs : List Nat) : Nat`, `totalAcc xs 0` (supplied) | |
| inductive | `Shelf` | `empty`, `bin (count : Nat) (left right : Shelf)` (supplied) | |
| def | `stock`, `bins` | `Shelf → Nat` (supplied) | |
| def | `restock` | `Shelf → Shelf` (supplied) | |
| theorem | `totalAcc_eq` | `(xs : List Nat) (acc : Nat) : totalAcc xs acc = total xs + acc` | standard |
| theorem | `totalFast_eq` | `(xs : List Nat) : totalFast xs = total xs` | standard |
| theorem | `stock_restock` | `(s : Shelf) : stock (restock s) = stock s + bins s` | standard |

"Standard" axioms are `propext`, `Quot.sound` and `Classical.choice`. No locked theorem has a
hypothesis, so this gate has no witness.

**Tactic policy.** What the course has introduced by lesson 08-06 on every path through it. The
Essentials path skips 08-03 and 08-05, so `fun_induction`, `fun_cases`, `induction … using`,
`rw … at`, `rwa` and `funext` are refused; `simp`, `split` and `grind` come later. `induction …
with`, `generalizing`, `revert`, `cases`, `rw` with a definition or a hypothesis, and `omega` are
allowed. No library lemma the course has not introduced.

## What the grader checks

`./prove check --gate 08` grades the file. A pass means the proofs were checked by the kernel
against the locked statements, the supplied definitions are unchanged, no `sorry` remains, each
theorem's axioms are within the standard list, and your regions keep to the tactic policy and
use none of the constructs of AUTHORING §7.9 (`axiom`, `set_option`, `native_decide` and the
rest). Hidden checks then apply your theorems to a concrete ledger, at a starting sum that is not
zero, and to a concrete shelf of four bins. They add no strength beyond the statement lock; they
are there so that a failure names the lesson to revisit.

How much to trust a local pass: the statement lock, the axiom list, the definition check and the
kernel replay are hard to fake. The tactic policy and the banned-construct check are honour-system
level, because you can edit anything on your machine, and elaborating a Lean file runs code. The
sandboxed verdict needs a Linux host with unprivileged user namespaces; otherwise it comes from
CI.

The paper item is `PAPER.md`; its rubric is "08-gate paper rubric" in
`chapters/08-induction/HINTS.md`. If the gate fails, read which check and which theorem the
report names. A failure on the shelf names 08-02, where the Essentials path meets one hypothesis
per subtree. If `totalAcc_eq` stops at `omega` with "a possible counterexample", and one of the
letters it lists stands for a term `totalAcc rest (…)`, that is the stuck step of lesson 08-04
(`demos/LoopStuck.lean`): reread its read-the-error block before you change anything else. The
statement is true; the letters are unknowns `omega` could not link, not a ledger where it fails. Retake on the twin (`./prove check --gate 08 --twin`) after at least a day.
On the math lens you may take the twin first; the primary is then your retake.

Done when: `./prove check --gate 08` prints "goal met: pass".
