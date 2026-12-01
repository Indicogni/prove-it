-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FirstEvals
Lesson 01-01: your first `#eval` lines. Put the cursor at the end of an `#eval` line and read the
value in the Infoview. Predict each value before you look. Natural numbers only, plus one line
of text; other types come in lesson 01-02.
-/
namespace FirstEvals

/-- `double n` is `n + n`. Lesson 01-03 shows how to write a definition like this one. -/
def double (n : Nat) : Nat := n + n

-- Which operation does Lean do first?
#eval 2 + 3 * 4 -- @at e1

-- A function applied to an expression that is not yet a number.
#eval double (1 + 2) -- @at e2

-- Euler's polynomial n * n + n + 41 at n = 40, from chapter 00.
#eval 40 * 40 + 40 + 41 -- @at euler

-- 2 to the power 64: in many languages this number does not fit in a machine integer.
#eval 2 ^ 64 -- @at big

-- Two pieces of text, joined.
#eval "Prove" ++ " It" -- @at text

end FirstEvals
