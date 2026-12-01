-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# TryCloses
Lesson 10-04. A theorem whose whole proof is `try?`. Lean prints the list of calls that worked,
and then the theorem is finished: `#print axioms` lists no `sorryAx`. It leaves out what the
proof says and why the claim holds.
-/
namespace TryCloses

/--
info: Try these:
  [apply] grind
  [apply] grind only
-/
#guard_msgs in
theorem two_mul_ne_seven (n : Nat) : 2 * n ≠ 7 := by
  try?

/-- info: 'TryCloses.two_mul_ne_seven' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms two_mul_ne_seven

end TryCloses
