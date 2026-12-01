---
id: 08-06-ex2
tier: core
minutes: 8
lesson: 08-06
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Sorted tails

`Sorted` has three rules: `nil` for `[]`, `single x` for `[x]`, and `cons x y rest hxy h` for `x :: y :: rest`, which needs `hxy : x ≤ y` and `h : Sorted (y :: rest)`. The file supplies three worked proofs as models: `sorted_125` builds a proof, `not_sorted_21` refutes one, and `sorted_tail` takes one apart.

1. `sorted_tail_tail`: a sorted list with two known elements in front; prove that what follows them is sorted. Start as `sorted_tail` does, with `cases h with`. Which rules can conclude `Sorted (x :: y :: rest)`? Read the state in the case you keep: you hold a proof about `y :: rest`. Take that one apart too, or use `sorted_tail` on it.
2. `sorted_head_le`: the first element is at most the second. Ask which rule built `h`; that rule needed exactly this fact.

The file ends with two witnesses: each theorem applied to the real derivation `sorted_125`, which `./prove check` proves once your proofs are done.

The file is `chapters/08-induction/exercises/06-ex2-sorted-tails/SortedTail.lean`. A math variant of the same skill is `08-06-ex2m`; do either.

Done when: `./prove check 08-06-ex2` prints "goal met: pass".
