-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The blueprint's two leaves must state what the README's table
-- says, with the arguments in the order (n) and (n h). A vacuous leaf satisfies names_used but
-- not these checks.
namespace BlueprintABound.Hidden
open BlueprintABound

/-- The learner's `two_mul_tri`: Gauss's formula, doubled. -/
-- @lesson 42-05
theorem two_mul_tri_states (n : Nat) : 2 * tri n = n * (n + 1) := by
  have h := BlueprintABound.two_mul_tri n
  omega

/-- The learner's `three_dvd_mul_succ`: 3 divides `n * (n + 1)` unless `n % 3 = 1`. -/
-- @lesson 42-05
theorem three_dvd_mul_succ_states (n : Nat) (h : n % 3 ≠ 1) : 3 ∣ n * (n + 1) := by
  have h' := BlueprintABound.three_dvd_mul_succ n h
  omega

end BlueprintABound.Hidden
