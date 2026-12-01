-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvalArithmetic
Lesson 01-01: `#eval` on arithmetic with no parentheses, then with them. Which operation does
Lean do first, and does a chain of subtractions group to the left or to the right? This file is
about whole numbers only; other kinds of number come in lesson 01-02.
-/
namespace EvalArithmetic

/-- info: 14 -/
#guard_msgs in
#eval 2 + 3 * 4

/-- info: 20 -/
#guard_msgs in
#eval (2 + 3) * 4

/-- info: 5 -/
#guard_msgs in
#eval 10 - 3 - 2

/-- info: 9 -/
#guard_msgs in
#eval 10 - (3 - 2)

/-- info: 26 -/
#guard_msgs in
#eval 2 * 3 + 4 * 5

-- The same expressions once more, with anchors, for the lesson's predictions.
#eval 2 + 3 * 4 -- @at noParens
#eval (2 + 3) * 4 -- @at parens
#eval 10 - 3 - 2 -- @at leftFirst
#eval 10 - (3 - 2) -- @at rightFirst

end EvalArithmetic
