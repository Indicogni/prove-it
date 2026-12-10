---
id: 40-02-ex1
tier: warm-up
minutes: 6
lesson: 40-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Head and tail

`HeadTail.lean` defines `Vec`, `map`, and the two functions of lesson 40-02 that take a vector of length `n + 1`: `head`, its first value, and `tail`, everything after it. Neither has a case for the empty vector. Both proofs are yours, from a blank `by`.

1. Prove `head_map`: converting every value with `f` and then taking the first gives `f` of the first value.
2. Prove `cons_head_tail`: putting the head back in front of the tail rebuilds the vector.
3. Prove `empty_reads_agree`: two functions out of `Fin 0` agree at every slot. `omega` is turned off in this item.

Before you write a line, predict: on `xs : Vec α (n + 1)`, how many cases does taking `xs` apart give? Then ask Lean, and compare. If Lean refuses a case you wrote, read its message: the lesson's REASON shows the same refusal in a definition.

File: `chapters/40-dependent-types/exercises/02-ex1-head-and-tail/HeadTail.lean`

Done when: `./prove check 40-02-ex1` prints "goal met: pass".
