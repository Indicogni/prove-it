-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# ImplementedBySwap
Lesson 24-05, read only (chapter 25 teaches this): `@[implemented_by]` tells the compiler to run
a different function in place of a definition. The proof below is about `decodeModel`. What does
`#eval` run?
-/
namespace ImplementedBySwap

/-- A faster whole-buffer decoder, built on `List.take`. -/
def decodeBufferFast : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => some (bytes.take len.toNat)

/-- The model: accept a buffer that holds exactly one frame. -/
@[implemented_by decodeBufferFast]
def decodeModel : List UInt8 → Option (List UInt8)
  | [] => none
  | len :: bytes => if bytes.length = len.toNat then some bytes else none

theorem decodeModel_short : decodeModel [5, 7, 8] = none := by
  decide

#eval decodeModel [5, 7, 8] -- @at evalShort

end ImplementedBySwap
