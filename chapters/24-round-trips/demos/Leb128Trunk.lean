-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Leb128Trunk
LEB128, a variable-length way to write a natural number in bytes: the primer in the README of
Gate 24's twin, and one canonicity example in lesson 24-04. Each byte carries seven bits of the
number, lowest group first; a byte of 128 or more says "another byte follows". How many bytes do
127, 128 and 300 take? The encoder carries a step budget, `fuel`, so that it is structurally
recursive and `decide` and `rfl` can evaluate it (09-03).
-/
namespace Leb128Trunk

/-- Write `n` in LEB128 using at most `fuel` bytes. -/
def varintGo : Nat → Nat → List UInt8
  | 0, _ => []
  | fuel + 1, n =>
    if n < 128 then [UInt8.ofNat n]
    else UInt8.ofNat (n % 128 + 128) :: varintGo fuel (n / 128)

/-- Write `n` in LEB128. The budget `n + 1` is more than `n` ever needs. -/
def encodeVarint (n : Nat) : List UInt8 := varintGo (n + 1) n

/-- Read one LEB128 number from the front of a stream, refusing a padded form. -/
def decodeVarint : List UInt8 → Option (Nat × List UInt8)
  | [] => none
  | b :: bytes =>
    if b.toNat < 128 then some (b.toNat, bytes)
    else
      match decodeVarint bytes with
      | some (m, rest) => if m = 0 then none else some (b.toNat - 128 + 128 * m, rest)
      | none => none

/-- Read one LEB128 number, without the padding check. -/
def decodeVarintLax : List UInt8 → Option (Nat × List UInt8)
  | [] => none
  | b :: bytes =>
    if b.toNat < 128 then some (b.toNat, bytes)
    else
      match decodeVarintLax bytes with
      | some (m, rest) => some (b.toNat - 128 + 128 * m, rest)
      | none => none

#eval 300 % 128 -- @at low300

#eval 300 % 128 + 128 -- @at lowFlag300

#eval 300 / 128 -- @at high300

#eval encodeVarint 5 -- @at enc5

#eval encodeVarint 127 -- @at enc127

#eval encodeVarint 128 -- @at enc128

#eval encodeVarint 300 -- @at enc300

#eval decodeVarint (encodeVarint 300 ++ [9]) -- @at dec300

#eval decodeVarint [128, 0] -- @at decPadded

#eval decodeVarintLax [128, 0] -- @at laxPadded

#eval decodeVarintLax [0] -- @at laxZero

#eval decodeVarint [128] -- @at decTruncated

/-! The encoder recurses on its budget, one less at each call, so plain `decide` and `rfl` can
evaluate it. -/

example : 300 % 128 = 44 ∧ 300 % 128 + 128 = 172 ∧ 300 / 128 = 2 := by decide

example : encodeVarint 300 = [172, 2] := by decide

example : encodeVarint 300 = [172, 2] := by rfl

example : decodeVarintLax [0] = some (0, []) := by decide

example : decodeVarintLax [128, 0] = some (0, []) := by decide

example : decodeVarint [128, 0] = none := by decide

example : decodeVarint [128] = none := by decide

end Leb128Trunk
