-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The learner states `divides3_iff` in `helpers`; the check pins it:
-- `Divides 3 b` holds exactly when `b % 3 = 0`, for every `b`.
namespace DecideDvd.Hidden
open DecideDvd

/-- Your `divides3_iff` restates "3 divides `b`" as a remainder, for every `b`. -/
-- @lesson 41-04
theorem divides3_iff_meaning (b : Nat) : Divides 3 b ↔ b % 3 = 0 := by
  first
  | exact divides3_iff b
  | exact (divides3_iff b).symm

end DecideDvd.Hidden
