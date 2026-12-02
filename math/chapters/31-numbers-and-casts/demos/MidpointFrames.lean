-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.NormNum

/-!
# MidpointFrames
Lesson 31-01: the midpoint a binary search probes, `mid lo hi`, rewritten one step at a time until
a number is left: once for `mid 3 8`, and once with the two arguments swapped, `mid 8 3`. Where
does the second one part from the paper answer? The file leaves out how compiled code runs.
-/
namespace MidpointFrames

/-- The midpoint a binary search probes: `lo` plus half the gap. -/
def mid (lo hi : ℕ) : ℕ := lo + (hi - lo) / 2

#eval mid 3 8 -- @at e1

#eval mid 8 3 -- @at e2

#eval (2 * (-7 / 2) + -7 % 2 : ℤ) -- @at e3

end MidpointFrames
