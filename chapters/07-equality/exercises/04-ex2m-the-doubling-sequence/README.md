---
id: 07-04-ex2m
tier: core
minutes: 8
lesson: 07-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The doubling sequence

A sequence of natural numbers is a function from `Nat` to `Nat`: its `n`-th term is the function's value at `n`. Two sequences are equal when they agree term by term. Prove two such identities.

1. `seq_double`: the sequence `n * 2` is the sequence `n + n`. The library fact `Nat.two_mul` has the `2` on the left; `Nat.mul_comm` puts it there.
2. `seq_consecutive_product`: the products of consecutive numbers, `(n + 1) * n`, form the sequence `n * n + n`. Here `rfl` cannot help: `*` looks at its second number, and that is the unknown `n`. `Nat.mul_add` spreads a product over a sum on its right, so turn the product round first, then multiply out and remove the `* 1`. The check asks for a rewrite here.

In both, name the index with `funext` first. Read the goal after each rewrite instead of predicting it.

The file is `chapters/07-equality/exercises/04-ex2m-the-doubling-sequence/DoublingSequence.lean`. A code variant of the same skill is `07-04-ex2`; do either.

Done when: `./prove check 07-04-ex2m` prints "goal met: pass".
