-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FloatGap
Lesson 24-05's math example. On paper, one tenth plus two tenths is three tenths. `Rat` holds
exact fractions; `Float` holds the 64-bit binary floating-point numbers most programs compute
with. Does the same sum come out the same in both?
-/
namespace FloatGap

#eval (1 / 10 : Rat) + 2 / 10 == 3 / 10 -- @at ratSum

#eval (0.1 : Float) + 0.2 == 0.3 -- @at floatSum

#eval (0.1 : Float) + 0.2 -- @at floatShown

end FloatGap
