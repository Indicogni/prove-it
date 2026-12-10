-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OddSumTask
Protected reference for gate 45: the English task of the package that answers it, written as a
contract (statements with `sorry` proofs). An accept of that package needs `ai-check` against a
contract like this one, which the learner writes from the task's sentence; the reference run of
the gate uses this file.
-/
namespace OddSumTask

/-- The sum of the first `n` odd numbers, `1 + 3 + ⋯ + (2n - 1)`: the agent writes it. -/
def oddSum : Nat → Nat := sorry

/-- The task's example: the first four odd numbers add up to 16. -/
theorem oddSum_four : oddSum 4 = 16 := sorry

/-- The task's sentence: the sum of the first `n` odd numbers is `n` squared. -/
theorem oddSum_eq_sq (n : Nat) : oddSum n = n * n := sorry

end OddSumTask
