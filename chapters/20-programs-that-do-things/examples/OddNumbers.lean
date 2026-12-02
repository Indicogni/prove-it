-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OddNumbers
The sum of the first `n` odd numbers, 1 + 3 + 5 + … + (2n − 1), computed by a loop over
`List.range n`, and the classical claim that it is `n * n`. The proof takes the same three steps
as the server-error count. Why does the fold lemma here need no accumulator but 0?
-/
namespace OddNumbers

/-- Add up `2 * i + 1` for `i = 0, 1, …, n - 1`: the first `n` odd numbers. -/
def oddSum (n : Nat) : Nat := Id.run do
  let mut s := 0
  for i in List.range n do
    s := s + (2 * i + 1)
  return s

#eval oddSum 4 -- @at four

/-- Step 1: the loop is a left fold over `List.range n`. -/
theorem oddSum_eq_foldl (n : Nat) :
    oddSum n = (List.range n).foldl (fun s i => s + (2 * i + 1)) 0 := by
  simp [oddSum] -- @at m1

/-- Step 2: the fold is `n * n`, by induction on `n`. The next number joins the list at its end. -/
theorem foldl_odd (n : Nat) : (List.range n).foldl (fun s i => s + (2 * i + 1)) 0 = n * n := by
  induction n with -- @at m2
  | zero => rfl -- @at m3
  | succ k ih =>
    rw [List.range_succ, List.foldl_append, ih, List.foldl_cons, List.foldl_nil] -- @at m4
    grind -- @at m5

/-- Step 3: chain them. -/
theorem oddSum_eq (n : Nat) : oddSum n = n * n := by
  rw [oddSum_eq_foldl, foldl_odd] -- @at m6

end OddNumbers
