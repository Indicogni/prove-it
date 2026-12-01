---
id: 12-01-ex1
tier: warm-up
minutes: 5
lesson: 12-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The zero sort

`zeroSort` returns as many zeros as its input has elements: on `[3, 1, 2, 1]` it returns four zeros. The file supplies `Sorted`, `SortsTo`, `mySort` and `zeroSort`, and two worked theorems about `mySort` as models: `mySort_sorted` (the empty list is sorted) and `mySort_wrong_length` (the length clause rejects `mySort` at the input `[1]`).

1. Prove `zeroSort_sorted_length`: for every list `xs`, `zeroSort xs` is sorted and as long as `xs`. So the statement "sorted, and the same length" accepts `zeroSort`.
2. Prove `zeroSort_not_sortsTo`: the full statement `SortsTo` does not hold for `zeroSort` on every input. Copy the shape of `mySort_wrong_length`: assume the claim for every list, use it at one input of your choice, and show that what it says there is false. One step more than the model: `SortsTo` is a definition of this file, so write `unfold SortsTo Sorted at h1` before `contradiction` (lesson 12-01, IN YOUR EDITOR).

The second proof is a **kill**: a proof that a statement is false for a wrong version.

File: `chapters/12-honest-statements/exercises/01-ex1-the-zero-sort/ZeroSort.lean`

Done when: `./prove check 12-01-ex1` prints "goal met: pass".
