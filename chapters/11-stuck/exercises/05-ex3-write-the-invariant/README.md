---
id: 11-05-ex3
tier: stretch
minutes: 15
lesson: 11-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Write the invariant

A customer opens a checking account with a deposit of 100. Money moves to savings in two steps. `send k` takes `k` plus a fee out of checking and puts `k` in transit; the bank keeps the fee, so it leaves the customer's money for good. A transfer that checking cannot pay for, fee included, changes nothing. `arrive` moves everything in transit into savings.

The claim, `Weak` in the file, is that checking and savings together never hold more than the deposit. It is true for every run, but it is not an invariant on its own: some state it allows breaks it in one step, though no run reaches that state. Find one before you go on.

You write the invariant `Inv`, a property of one wallet, and prove the three facts every inductive invariant needs. The supplied theorem `run_weak` turns them into the claim for every run, whatever `Inv` says.

1. GAP s1: define `Inv`. Write it with the wallet's three fields, numbers, `+`, `≤`, `=` and the connectives. The grader refuses anything else, including `Weak` by name.
2. GAP g1, `inv_start`: the start satisfies `Inv`.
3. GAP g2, `inv_step`: every event, from a wallet that satisfies `Inv`, gives a wallet that satisfies `Inv`. A transfer has two cases, the one checking can pay for and the one it cannot.
4. GAP g3, `inv_weak`: `Inv` gives the claim.

The grader also tries the answers that say nothing: an `Inv` that is always true fails `inv_weak`, one that is always false fails `inv_start`, and the claim itself fails `inv_step`.

The file is `chapters/11-stuck/exercises/05-ex3-write-the-invariant/WriteTheInvariant.lean`.

Done when: `./prove check 11-05-ex3` prints "goal met: pass".
