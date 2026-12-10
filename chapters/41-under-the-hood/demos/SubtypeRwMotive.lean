-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SubtypeRwMotive
Lesson 41-04: two values of the subtype `{n : Nat // n ≠ 0}`, taken apart into a number and a
proof each, and an equation `a = b` of their numbers. Can `rw [h]` replace `a` by `b` in the goal?
Look at the type of `ha`: which number does it mention?
-/
namespace SubtypeRwMotive

example (a b : Nat) (ha : a ≠ 0) (hb : b ≠ 0) (h : a = b) :
    (⟨a, ha⟩ : {n : Nat // n ≠ 0}) = ⟨b, hb⟩ := by
  rw [h]

end SubtypeRwMotive
