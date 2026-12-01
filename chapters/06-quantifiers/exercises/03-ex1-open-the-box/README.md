---
id: 06-03-ex1
tier: warm-up
minutes: 5
lesson: 06-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Open the box

A proof of `∃` is a sealed box: a witness and a proof about it. To use one, you open it. The first theorem in the file, `no_nat_below_zero`, is worked for you: the goal `¬ ∃ n : Nat, n < 0` assumes a box, so `rintro ⟨n, hn⟩` assumes it and opens it in one line, and `Nat.not_lt_zero` finishes. Read it, then fill the GAP.

1. `counterexample_refutes`: the hypothesis `h : ∃ n, ¬ P n` says some number fails `P`, but not which one. `intro hall` is supplied, so the goal in the GAP is `False`, and `hall` says every number has `P`.
2. Open `h` first, with `obtain` and a pattern of two names. Then use `hall` at the number the box gave you.

The witness at the end of the file is supplied: it builds a box from the number 5 (building a box is lesson 06-04's subject).

The file is `chapters/06-quantifiers/exercises/03-ex1-open-the-box/OpenTheBox.lean`.

Done when: `./prove check 06-03-ex1` prints "goal met: pass".
