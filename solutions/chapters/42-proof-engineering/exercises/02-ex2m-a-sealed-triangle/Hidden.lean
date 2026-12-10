-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The helpers must state the value of tri 0 and the step from tri n
-- to tri (n + 1), as the README asks. A vacuous helper (tri (n + 1) = tri (n + 1)) satisfies
-- names_used but not this check.
namespace SealedTriangle.Hidden
open TriSealed

/-- The learner's `tri_zero` gives the value of `tri 0`. -/
-- @lesson 42-02
theorem tri_zero_states : tri 0 = 0 := by
  have h := SealedTriangle.tri_zero
  omega

/-- The learner's `tri_succ` gives `tri (n + 1)` from `tri n`. -/
-- @lesson 42-02
theorem tri_succ_states (n : Nat) : tri (n + 1) = tri n + (n + 1) := by
  have h := SealedTriangle.tri_succ n
  omega

end SealedTriangle.Hidden
