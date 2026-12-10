-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TriangularTask
Protected reference for the gate 45 twin: the English task of the package that answers it,
written as a contract (statements with `sorry` proofs). An accept of that package needs `ai-check`
against a contract like this one, which the learner writes from the task's sentence; the
reference run of the twin uses this file.
-/
namespace TriangularTask

/-- The sum `0 + 1 + 2 + ⋯ + n`: the agent writes it. -/
def tri : Nat → Nat := sorry

/-- The task's example: twice `0 + 1 + 2 + 3 + 4` is `4 * 5`. -/
theorem tri_four : tri 4 = 10 := sorry

/-- The task's sentence: twice the sum `0 + 1 + ⋯ + n` is `n * (n + 1)`. -/
theorem two_mul_tri (n : Nat) : 2 * tri n = n * (n + 1) := sorry

end TriangularTask
