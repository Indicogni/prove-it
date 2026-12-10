---
id: 40-02-ex2
tier: core
minutes: 15
lesson: 40-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read a slot

A sensor sends its readings in batches of exactly `n`. In `SlotGet.lean` a batch is a `Vec Nat n` (any `Vec α n` works the same way), and a slot of the batch is a value of `Fin n`, a number below `n`. The type of `get` is given; its body is yours:

> `xs.get i` is the reading at slot `i` of `xs`. Slot 0 holds the first reading; slot `k + 1` is slot `k` of the readings after the first.

1. Write `Vec.get` in the `s1` region. Its type, `Vec α n → Fin n → α`, stays as given. In its patterns, write the constructors as `cons a xs` (the definition is named `Vec.get`, so Lean finds `cons` in the namespace `Vec`) or in full as `Vec.cons a xs`. The short form `.cons a xs` is valid Lean, but the course does not use it and the check refuses it (lesson 40-01).
2. Prove the locked theorems about your `get`. `get_zero` and `get_succ` are the two sentences of the description as equations: the `Fin` values in them are written `⟨slot, proof that the slot is in range⟩`, and the library names inside, `Nat.zero_lt_succ` and `Nat.succ_lt_succ`, only build those range proofs (you do not need them yourself). `get_last` reads a concrete batch.
3. Write `ReadsCopies g` in region `s2`: the statement that a reader `g` finds the copied value in every slot of a batch of copies, `Vec.replicate n a` (a batch of `n` copies of `a`), for every length. Then prove `get_replicate : ReadsCopies Vec.get`, and `kills_getOrZero`: an earlier attempt, `getOrZero`, which returns a default 0 for every slot, does not satisfy your statement. Nobody grades your statement by reading it: the grader refutes it on `getOrZero` and applies it at every length, value and slot.

4. Prove `check_slot_zero`. Every third slot of a batch holds a checksum, and `isCheckSlot i` says whether slot `i` is one, by matching on `i.val % 3`. A checksum slot has remainder 0. This fact is where the lesson's last move, `cases h : e`, is the direct route: the check asks for `cases` in this proof (so write `cases h : e` here, not its `rcases` form) and refuses `omega` in it.

If a theorem will not go through, your definition may say something other than the description: change the definition, not the theorem. The check refuses library vectors and lists inside `get`, so the definition must take the vector apart itself.

File: `chapters/40-dependent-types/exercises/02-ex2-read-a-slot/SlotGet.lean`

Done when: `./prove check 40-02-ex2` prints "goal met: pass".
