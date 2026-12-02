---
id: 20-02-ex3
tier: stretch
minutes: 20
lesson: 20-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Replay is idempotent

A payment server must not lose a payment when it crashes. A common design is a **write-ahead log**: before the server applies a payment to its balances, it appends the payment to a log file on disk. If the server crashes after writing the log but before or during the update, it restarts, reads the log, and applies the entries again. That is a **replay**. A replay may apply an entry that was already applied before the crash, so applying an entry must be **idempotent**: applying it twice has the same effect as applying it once.

The file models one entry and the server's state. `Ledger` holds two balances, the vault and the clearing account, and `applied`, the ids of every entry already applied. `applyEntry` does nothing if the entry's id is already in `applied`; otherwise it records the id, and moves the amount from the vault to clearing if the vault holds enough. A refused entry is recorded too, so a replay refuses it again.

1. `applyEntry_marks`: after `applyEntry`, the entry's id is recorded. `unfold applyEntry` and `split` the first `if`. In the first branch the goal is the `if`'s own condition, which the context holds. In the second, split again; in each branch `simp` sees a list that starts with the id.
2. `applyEntry_of_seen`: if the id is already recorded, nothing changes. Unfold, then rewrite the `if` with `ite_eq_left h` (lesson 11-01), which picks the `then` branch of an `if` whose condition is `h`.
3. `applyEntry_idem`: twice is once. No unfolding: apply `applyEntry_of_seen` to the state after one application, and `applyEntry_marks` gives the hypothesis it needs.
4. `applyEntry_conserves`: the sum of the two balances does not change. Unfold and split as in step 1. In the branch that moves money, the hypothesis `e.amount ≤ s.vault` is what makes `s.vault - e.amount + (s.clearing + e.amount)` equal to `s.vault + s.clearing` on `Nat`, where subtraction stops at zero; `simp only []` exposes the two fields, and `omega` does the arithmetic.

A witness, supplied, applies `applyEntry_of_seen` to a ledger that has already applied transaction 4.

`TxId` derives `DecidableEq`. When you are done, try changing that one word to `BEq` (outside the gaps, so undo it afterwards) and run the check again: `simp` stops in `applyEntry_marks`, because nothing then promises that an id is `==` to itself. `demos/ReflNotPromised.lean` pins the same stop on a smaller goal.

This item is off the clock, about 20 minutes.

The file is `chapters/20-programs-that-do-things/exercises/02-ex3-replay-is-idempotent/LedgerReplay.lean`.

Done when: `./prove check 20-02-ex3` prints "goal met: pass".
