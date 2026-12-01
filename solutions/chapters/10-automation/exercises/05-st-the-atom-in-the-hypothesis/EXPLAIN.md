<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 10-05-st · Model answer

The report's `where` lines name `b := ↑k * ↑k`: the goal, multiplied out, contains `k * k`, but the hypothesis still says `k * (k + 1)`, a product with a sum inside that `omega` treats as one more unknown number. Nothing links the two, so `omega` cannot use the hypothesis to pin down `k * k`, and its report never mentions `k * (k + 1)` at all. The fix is to rewrite the hypothesis with the same lemmas: `simp only [sumTo, Nat.mul_add, Nat.add_mul] at ih ⊢`. Then both sides speak the atoms `sumTo k`, `k * k` and `k`, and the step is linear.
