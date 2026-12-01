<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-02-ex3 · model answer

The formula goes by induction on `n`, and the step starts by opening the definition once, so the goal mentions `sumOdd k` as the hypothesis does; `rw [ih]` then replaces it by `k * k`. What is left multiplies `k + 1` by itself, one product that `omega` treats as an unknown number. `Nat.add_mul` splits it into `k * (k + 1) + 1 * (k + 1)`, and `Nat.mul_add` twice multiplies each part out, so the only product left is `k * k`, the same atom on both sides, and the rest is linear: `omega` closes it. `omega` alone fails on the step because a product of two expressions containing `k` is one atom to it. The statement has no hypotheses and says nothing about `Int` or real numbers.
