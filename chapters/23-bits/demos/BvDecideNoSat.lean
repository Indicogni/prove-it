-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# BvDecideNoSat
Lesson 23-03: two claims that `bv_decide` closes, one about swapping the operands of `+`, one
about a fixed value that wraps. Compare their axiom lists with the midpoint's in
`BvDecideFootprint`. What is missing here, and why?
-/
namespace BvDecideNoSat

theorem add_swap (x y : UInt64) : x + y = y + x := by
  bv_decide

/-- info: 'BvDecideNoSat.add_swap' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms add_swap

theorem max_plus_two : (0xFFFF_FFFF_FFFF_FFFF : UInt64) + 2 = 1 := by
  bv_decide

/-- info: 'BvDecideNoSat.max_plus_two' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms max_plus_two

end BvDecideNoSat
