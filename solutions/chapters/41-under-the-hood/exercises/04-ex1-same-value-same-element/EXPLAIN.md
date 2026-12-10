<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 41-04-ex1 · model answer

`same_point` is `rfl`: the two pairs have the same number, and their proofs `h₁` and `h₂` are proofs of the same proposition `a ≠ 0`, so the type checker counts them as the same term (definitional proof irrelevance). The proof never looks at `h₂`, which is why the check reports it unused; the statement is the lesson. `val_ext` cannot be `rfl` at once, because `x` and `y` are unknown pairs. `cases x` and `cases y` take them apart into numbers and proofs, `cases h` uses the equation of the numbers to replace one by the other, and then the two pairs differ only in their proofs, so `rfl` closes it. The theorems say nothing about subtypes other than `NonZero`, and nothing about how a program stores the pair.
