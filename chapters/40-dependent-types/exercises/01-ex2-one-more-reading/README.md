---
id: 40-01-ex2
tier: core
minutes: 10
lesson: 40-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# One more reading

A batch of sensor readings is a `Vec Nat n`: exactly `n` readings, the length in the type. When a new reading arrives, it goes at the end of the batch, after every reading already there. You write that operation from this description, and then prove what it does.

1. Write the body of `Vec.snoc`. Its type is fixed, `Vec α n → α → Vec α (n + 1)`: one value more than before. A pattern match on the batch is the natural shape, as in `toList`. Before you write it, ask whether each case's result has the length the type promises, by computing, as Lean will.
2. Prove `kills_empty` and `kills_three`: what your function returns for the empty batch and for the batch 12, 15 when the reading 11 arrives. If your definition is right, both sides compute to the same vector. (A theorem named `kills_…` pins your definition: a wrong `snoc` makes it false.)
3. Write `AppendsAtEnd s` in region `s2`: the statement that `s`, any function with the type of `snoc` on batches of numbers, adds the reading at the end of every batch, after every reading already there.
4. Prove `toList_snoc : AppendsAtEnd Vec.snoc`, and `kills_pushFront`: an earlier attempt, `pushFront`, which puts the reading in front, does not satisfy your statement. Nobody reads your statement: the grader refutes it on `pushFront`, so a statement every function satisfies fails, and applies it at every batch, so a statement about only some batches fails too.

The grader also checks that your definition uses only the vector's own constructors and `snoc` itself.

File: `chapters/40-dependent-types/exercises/01-ex2-one-more-reading/OneMoreReading.lean`

Done when: `./prove check 40-01-ex2` prints "goal met: pass".
