-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DeprecatedIfPos
Another assistant suggestion: rewrite an `if` whose condition holds with `if_pos`, a name that
older Lean code uses everywhere. The proof is accepted. Is anything printed?
-/
namespace DeprecatedIfPos

/--
warning: `if_pos` has been deprecated: Use `ite_eq_left` instead

Hint: Replace the deprecated name:
  i̵f̵_̵p̵o̵s̵i̲t̲e̲_̲e̲q̲_̲l̲e̲f̲t̲
-/
#guard_msgs in
/-- When the condition holds, the `if` gives its first branch. -/
theorem if_first (c : Bool) (a b : Nat) (h : c = true) :
    (if c = true then a else b) = a := by
  rw [if_pos h]

end DeprecatedIfPos
