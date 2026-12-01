-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# JunkValues
Division, remainder and subtraction on `Nat` and `Int`, at the inputs where paper mathematics has
no answer or a negative one. Predict each output before you read it.
-/
namespace JunkValues

#eval (7 : Nat) / 0 -- @at natDivZero

#eval (7 : Nat) % 0 -- @at natModZero

#eval (0 : Nat) - 1 -- @at natZeroSubOne

#eval (7 : Nat) / 2 -- @at natSevenHalf

#eval (7 : Int) / 0 -- @at intDivZero

#eval (3 : Nat) - 5 + 5 -- @at subThenAdd

theorem seven_div_zero : (7 : Nat) / 0 = 0 := by
  decide

theorem zero_sub_one : (0 : Nat) - 1 = 0 := by
  decide

end JunkValues
