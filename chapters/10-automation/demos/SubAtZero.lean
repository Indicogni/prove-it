-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SubAtZero
What `x - 1 + 1` evaluates to at the one input where the hook's claim fails, and at its
neighbour. Natural-number subtraction stops at 0 (lesson 01-02), so the subtraction loses the
one that the addition puts back.
-/
namespace SubAtZero

#eval (0 : Nat) - 1 + 1 -- @at zero

#eval (1 : Nat) - 1 + 1 -- @at one

end SubAtZero
