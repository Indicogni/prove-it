-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PatternMissesVariable
`size_le` from `GrindPattern`, with a shorter pattern: `size xs` instead of `size (x :: xs)`.
`grind` would then fire the lemma on every `size` it sees. Does Lean accept the pattern? If
not, what does it say is missing?
-/
namespace PatternMissesVariable

/-- How many items a stack holds. -/
def size (xs : List Nat) : Nat := xs.length

/-- Pushing an item never makes a stack smaller. -/
theorem size_le (x : Nat) (xs : List Nat) : size xs ≤ size (x :: xs) := by
  unfold size
  simp

-- A pattern that does not mention `x`.
/--
error: invalid pattern(s) for `size_le`
  [size #0]
the following theorem parameters cannot be instantiated:
  x : Nat
-/
#guard_msgs in
grind_pattern size_le => size xs

end PatternMissesVariable
