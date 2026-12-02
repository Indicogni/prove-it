-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LongPayloadDecide
The chapter's Mixed item needs a fact about the longest payload a frame allows: 255 zero bytes are
fewer than 256. Can `decide` evaluate the length of 255 bytes? Can `decide +kernel` (23-05)?
-/
namespace LongPayloadDecide

/-- A payload of `n` zero bytes. -/
def zeros : Nat → List UInt8
  | 0 => []
  | n + 1 => 0 :: zeros n

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
example : (zeros 255).length < 256 := by
  decide

theorem zeros_fit : (zeros 255).length < 256 := by
  decide +kernel

end LongPayloadDecide
