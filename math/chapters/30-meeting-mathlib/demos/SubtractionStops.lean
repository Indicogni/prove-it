-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SubtractionStops
Lesson 30-05, code lens: one subtraction, `3 - 5`, computed in three types that all print it the
same way. What does each type answer? And what does `0 ≤ a - b` say about natural numbers?
-/
namespace SubtractionStops

#eval ((3 : ℕ) - 5, (3 : ℤ) - 5, (3 : UInt8) - 5) -- @at s1

/-- On natural numbers, `0 ≤ a - b` for every `a` and `b`. -/
example (a b : ℕ) : 0 ≤ a - b := Nat.zero_le (a - b)

end SubtractionStops
