-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas

/-!
# FindTheName
Lesson 46-01: a name you have never seen, found from the goal. The hook needs one consequence of
rank–nullity: a map from `ℚ³` to the smaller `ℚ²` sends some nonzero vector to zero, that is, its
kernel is not `⊥`. Has someone proved that consequence already, for every pair of dimensions? Write
it as a goal and ask `exact?` (lesson 30-03).
-/
namespace FindTheName

open Module

/--
info: Try this:
  [apply] exact LinearMap.ker_ne_bot_of_finrank_lt h
-/
#guard_msgs (whitespace := lax) in
example (f : (Fin 3 → ℚ) →ₗ[ℚ] (Fin 2 → ℚ))
    (h : finrank ℚ (Fin 2 → ℚ) < finrank ℚ (Fin 3 → ℚ)) : LinearMap.ker f ≠ ⊥ := by
  exact?

end FindTheName
