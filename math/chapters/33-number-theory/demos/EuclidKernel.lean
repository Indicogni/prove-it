-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib
/-!
# EuclidKernel
Beyond this course's tactic set. `decide` stops at `euclid` because Lean marks a definition built
with a measure as one not to unfold. `decide +kernel` hands the question to the kernel, which
unfolds it anyway, slowly. Read-only: no exercise asks for this tactic.
-/
namespace EuclidKernel

/-- Euclid's algorithm, with the measure `b` and the proof that it shrinks at every call. -/
def euclid (a b : ℕ) : ℕ :=
  if b = 0 then a else euclid b (a % b)
termination_by b
decreasing_by exact Nat.mod_lt a (by omega)

/-- The kernel unfolds the definition and checks the answer. -/
example : euclid 252 198 = 18 := by
  decide +kernel

end EuclidKernel
