-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ByteBasics
Lesson 24-01's bytes. A `UInt8` holds a whole number from 0 to 255. `b.toNat` reads a byte as a
`Nat`; `UInt8.ofNat n` writes a `Nat` into one byte. What happens to a number that does not fit?
The last theorem is the one fact about bytes every frame proof in this chapter uses.
-/
namespace ByteBasics

#eval (200 : UInt8).toNat -- @at toNat200

#eval ([0x2A, 0xFF] : List UInt8) -- @at hexList

#eval (UInt8.ofNat 255).toNat -- @at ofNat255

#eval (UInt8.ofNat 256).toNat -- @at ofNat256

#eval (UInt8.ofNat 300).toNat -- @at ofNat300

#eval (255 : UInt8) + 1 -- @at wrapAdd

/-- A length below 256 survives the trip through one byte. -/
theorem toNat_lenByte (n : Nat) (h : n < 256) : (UInt8.ofNat n).toNat = n := by
  simp only [UInt8.toNat_ofNat'] -- @at s1
  omega -- @at s2

end ByteBasics
