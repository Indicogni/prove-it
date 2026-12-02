<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 34-mx · Model answer

**Step 1, the statement at `n = 0` without `hn`.** The left side is the empty sum, 0, divided by `(0 : ℚ)`, and Lean's division by zero gives 0 (lesson 12-03), so the left side is 0. The right side is `((0 : ℚ) - 1) / 2`, which is `-1/2`. The two differ, so without `hn` the statement is false, and `hn : 0 < n` is what rules this case out.

**Model explanation.** I proved that for every `n ≥ 1` the average of 0, 1, …, n − 1, computed in `ℚ`, is `(n − 1) / 2`. The work is a fact about natural numbers moved into `ℚ`: Mathlib's `Finset.sum_range_id_mul_two` says the sum over `Finset.range n`, times 2, is `n * (n - 1)` in `ℕ`. Casting both sides to `ℚ` needs care at `n - 1`, a `ℕ` subtraction that stops at 0, so `Nat.cast_sub` with the guard `1 ≤ n` turns it into a subtraction in `ℚ`. Then `field_simp` clears the denominator `n`, which needs `(n : ℚ) ≠ 0`, the same fact `hn` provides, and `linarith` finishes. The theorem says nothing about averages of other finite sets, and the witness `average_four` shows its hypothesis can hold.
