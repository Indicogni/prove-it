-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# ClassicalByContra
Lesson 30-01: `by_contra` on a proposition `p` about which Lean knows nothing. Lesson 05-06 asked
which way of "assuming the opposite" needs a classical axiom. Which axioms does this proof rest on?
-/
namespace ClassicalByContra

/-- If `p` is not false, then `p` holds: proof by contradiction, with Mathlib's `by_contra`. -/
theorem of_not_not_prop (p : Prop) (h : ¬¬p) : p := by
  by_contra hp -- @at c1
  exact h hp -- @at c2

end ClassicalByContra
