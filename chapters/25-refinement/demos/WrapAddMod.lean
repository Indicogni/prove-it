-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrapAddMod
Lesson 25-02: `wrapAdd` is a fast stand-in for `(i + n) % cap`. Here it is compared with `%` on
three inputs, then proved equal to it under a precondition. Which input breaks the precondition,
and what does `wrapAdd` answer there?
-/
namespace WrapAddMod

/-- `(i + n) % cap` with one comparison and no division, for `i < cap` and `n ≤ cap`. -/
def wrapAdd (cap i n : Nat) : Nat :=
  if i + n < cap then i + n else i + n - cap

/-- info: (2, 2) -/
#guard_msgs in
#eval (wrapAdd 8 1 1, (1 + 1) % 8)

/-- info: (1, 1) -/
#guard_msgs in
#eval (wrapAdd 8 6 3, (6 + 3) % 8)

/-- info: (11, 3) -/
#guard_msgs in
#eval (wrapAdd 8 6 13, (6 + 13) % 8)

#eval (wrapAdd 8 1 1, (1 + 1) % 8) -- @at inside
#eval (wrapAdd 8 6 3, (6 + 3) % 8) -- @at wraps
#eval (wrapAdd 8 6 13, (6 + 13) % 8) -- @at outside
#eval wrapAdd 8 6 13 -- @at fastOutside
#eval (6 + 13) % 8 -- @at modOutside

/-- Inside its precondition, the fast version computes the remainder. -/
theorem wrapAdd_eq_mod (cap i n : Nat) (hi : i < cap) (hn : n ≤ cap) :
    wrapAdd cap i n = (i + n) % cap := by
  unfold wrapAdd
  split
  · rw [Nat.mod_eq_of_lt (by omega)]
  · rw [Nat.mod_eq_sub_mod (by omega), Nat.mod_eq_of_lt (by omega)]

/-- info: Nat.mod_eq_of_lt {a b : Nat} (h : a < b) : a % b = a -/
#guard_msgs in
#check Nat.mod_eq_of_lt

/-- info: Nat.mod_eq_sub_mod {a b : Nat} (h : a ≥ b) : a % b = (a - b) % b -/
#guard_msgs in
#check Nat.mod_eq_sub_mod

end WrapAddMod
