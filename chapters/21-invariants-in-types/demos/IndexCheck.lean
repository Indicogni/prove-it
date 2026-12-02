-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# IndexCheck
Lesson 21-01. The edge service appends each request id to an array and then reads the entry it
added last, at the old size. `lastPushed` writes that read with no hypothesis and no proof. Does
Lean accept it? The two theorems ask for the bound the read needs, once from `omega` alone and
once from `simp`. Which one closes it, and what does the other print?
-/
namespace IndexCheck

/-- The request id appended last: the entry at the old size of the array. -/
def lastPushed (ids : Array Nat) (id : Nat) : Nat := (ids.push id)[ids.size]

/-- info: 42 -/
#guard_msgs in
#eval lastPushed #[7, 9] 42

/--
error: omega could not prove the goal:
a possible counterexample may satisfy the constraints
  b ≥ 0
  a ≥ 0
  a - b ≥ 0
where
 a := ↑ids.size
 b := ↑(ids.push id).size
-/
#guard_msgs in
theorem pushed_bound_omega (ids : Array Nat) (id : Nat) : ids.size < (ids.push id).size := by
  omega

theorem pushed_bound_simp (ids : Array Nat) (id : Nat) : ids.size < (ids.push id).size := by
  simp

/-- info: Array.size_push.{u} {α : Type u} {xs : Array α} (v : α) : (xs.push v).size = xs.size + 1 -/
#guard_msgs in
#check Array.size_push

end IndexCheck
