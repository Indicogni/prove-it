-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OverflowCounts
Lesson 23-02. How common is the midpoint bug? At width 4 every pair can be listed: count the pairs
with `lo ≤ hi`, then the ones where `(lo + hi) / 2` leaves the range. Then three numbers the
lesson uses: the pairs of bytes, the largest word in hexadecimal, and the cube of the largest word
modulo 9. Predict each count first.
-/
namespace OverflowCounts

/-- The naive midpoint at width 4. -/
def midNaive4 (lo hi : BitVec 4) : BitVec 4 := (lo + hi) / 2

/-- Every pair of 4-bit numbers, 16 values each. -/
def pairs4 : List (BitVec 4 × BitVec 4) :=
  (List.range 16).flatMap fun l => (List.range 16).map fun h => (BitVec.ofNat 4 l, BitVec.ofNat 4 h)

/-- Does the naive midpoint of the pair stay between `lo` and `hi`? -/
def inRange (p : BitVec 4 × BitVec 4) : Bool :=
  decide (p.1 ≤ midNaive4 p.1 p.2) && decide (midNaive4 p.1 p.2 ≤ p.2)

-- All pairs, the pairs with lo ≤ hi, and the pairs with lo ≤ hi whose midpoint leaves the range.
#eval pairs4.length -- @at allPairs
#eval (pairs4.filter fun p => decide (p.1 ≤ p.2)).length -- @at orderedPairs
#eval (pairs4.filter fun p => decide (p.1 ≤ p.2) && !inRange p).length -- @at failingPairs

-- Pairs of bytes: 256 values each.
#eval 256 * 256 -- @at bytePairs

-- The largest 64-bit word, as hexadecimal digits.
#eval Nat.toDigits 16 18446744073709551615 -- @at maxHex

-- The largest word, cubed at 64 bits, then its remainder modulo 9.
#eval (0xFFFF_FFFF_FFFF_FFFF : UInt64) * 0xFFFF_FFFF_FFFF_FFFF * 0xFFFF_FFFF_FFFF_FFFF -- @at maxCubed
#eval (0xFFFF_FFFF_FFFF_FFFF : UInt64) * 0xFFFF_FFFF_FFFF_FFFF * 0xFFFF_FFFF_FFFF_FFFF % 9 -- @at maxCubedMod9

end OverflowCounts
