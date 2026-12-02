-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PowDepth
Lesson 23-05: why `decide` stops on `2 ^ 64 - 1` but not on a hex numeral. Two closed claims about
powers of 2 at type `UInt64`. `UInt64` computes a power by multiplying once per unit of the
exponent. Does `decide` reach both exponents?
-/
namespace PowDepth

theorem pow_forty : (2 : UInt64) ^ 40 = 0x100_0000_0000 := by
  decide

/--
error: maximum recursion depth has been reached
use `set_option maxRecDepth <num>` to increase limit
use `set_option diagnostics true` to get diagnostic information
-/
#guard_msgs in
theorem pow_sixty_three : (2 : UInt64) ^ 63 = 0x8000_0000_0000_0000 := by
  decide

theorem pow_sixty_three_kernel : (2 : UInt64) ^ 63 = 0x8000_0000_0000_0000 := by
  decide +kernel

end PowDepth
