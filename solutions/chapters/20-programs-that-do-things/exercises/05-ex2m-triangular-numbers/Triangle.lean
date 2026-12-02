-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Triangle
Core 20-05-ex2m. The triangular number `triangle n` is 1 + 2 + … + n, the number of dots in a
triangle with `n` rows, here computed by a `for` loop over `List.range n`. The claim is Gauss's
formula, doubled so that it needs no division: `2 * triangle n = n * (n + 1)`. Prove it in the
three steps of lesson 20-05. Where does `List.range (k + 1)` put its new number?
-/
namespace Triangle

/-- Add up `i + 1` for `i = 0, 1, …, n - 1`: the numbers 1 to `n`. -/
def triangle (n : Nat) : Nat := Id.run do
  let mut s := 0
  for i in List.range n do
    s := s + (i + 1)
  return s

/-- Step 1: the loop is a left fold over `List.range n`. -/
theorem triangle_eq_foldl (n : Nat) :
    triangle n = (List.range n).foldl (fun s i => s + (i + 1)) 0 := by
  -- >>> GAP g1 (core): show the loop is this fold.
  simp [triangle]
  -- <<< GAP g1

/-- Step 2: twice the fold is `n * (n + 1)`. -/
theorem two_mul_foldl (n : Nat) :
    2 * (List.range n).foldl (fun s i => s + (i + 1)) 0 = n * (n + 1) := by
  -- >>> GAP g2 (core): induction on n; split the range into the old part and the new number.
  induction n with
  | zero => rfl
  | succ k ih =>
    rw [List.range_succ, List.foldl_append, List.foldl_cons, List.foldl_nil]
    grind
  -- <<< GAP g2

/-- Step 3: Gauss's formula, doubled. -/
theorem two_mul_triangle (n : Nat) : 2 * triangle n = n * (n + 1) := by
  -- >>> GAP g3 (core): chain the two lemmas.
  rw [triangle_eq_foldl, two_mul_foldl]
  -- <<< GAP g3

end Triangle
