-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ModOpaque
Lesson 25-02: the same bound asked twice. A ring buffer that computes its next slot with `%`
needs `(i + n) % cap < cap`; one that uses `wrapAdd` needs `wrapAdd cap i n < cap`. Both are
true when `i < cap` and `n < cap`. Which of the two can `omega` prove?
-/
namespace ModOpaque

/-- `(i + n) % cap` with one comparison and no division, for `i < cap` and `n ≤ cap`. -/
def wrapAdd (cap i n : Nat) : Nat :=
  if i + n < cap then i + n else i + n - cap

/-- The slot bound for the version with `%`. -/
theorem mod_slot_lt (cap i n : Nat) (hi : i < cap) (hn : n < cap) : (i + n) % cap < cap := by
  omega

/-- The slot bound for the version with `wrapAdd`. -/
theorem wrapAdd_slot_lt (cap i n : Nat) (hi : i < cap) (hn : n < cap) :
    wrapAdd cap i n < cap := by
  unfold wrapAdd -- @at w1
  split -- @at w2
  · omega -- @at w3
  · omega -- @at w4

end ModOpaque
