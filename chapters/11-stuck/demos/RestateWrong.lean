-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RestateWrong
Lesson 11-06: a restatement with `show` that changes the claim. Does Lean accept it?
-/
namespace RestateWrong

/-- `n` is even: dividing by 2 leaves no remainder. -/
def isEven (n : Nat) : Prop := n % 2 = 0

/-- Adding 2 keeps a number even. -/
theorem even_add_two (n : Nat) : isEven n → isEven (n + 2) := by
  show n % 2 = 0 → (n + 2) % 2 = 1
  omega

end RestateWrong
