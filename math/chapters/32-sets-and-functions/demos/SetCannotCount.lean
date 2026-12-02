-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Card
/-!
# SetCannotCount
Lesson 32-05: what a program can and cannot ask a `Set`. Membership in a set written by listing its
elements can be decided and evaluated. Can Lean print the set itself? Can it count the elements,
with Mathlib's `Set.ncard`, by running code?
-/
namespace SetCannotCount

/-- info: true -/
#guard_msgs in
#eval (2 : ℕ) ∈ ({1, 2, 3} : Set ℕ)

/--
error: Could not synthesize a `ToExpr`, `Repr`, or `ToString` instance for type
  Set ℕ
-/
#guard_msgs in
#eval ({1, 2, 3} : Set ℕ)

/--
error: failed to compile definition, consider marking it as 'noncomputable' because it depends on 'Set.ncard', which is 'noncomputable'
-/
#guard_msgs in
#eval ({3, 1, 2, 1} : Set ℕ).ncard

end SetCannotCount
