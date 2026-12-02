-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrapOrTruncate
Lesson 23-01. The same subtraction, 3 minus 5, at four types: `Nat`, `Int`, `UInt8` and
`UInt64`. Which type stops at zero, which goes below zero, and which wraps to the top of its
range? Predict each line before you read its value.
-/
namespace WrapOrTruncate

#eval (3 : Nat) - 5 -- @at nat

#eval (3 : Int) - 5 -- @at int

#eval (3 : UInt8) - 5 -- @at u8

#eval (3 : UInt64) - 5 -- @at u64

end WrapOrTruncate
