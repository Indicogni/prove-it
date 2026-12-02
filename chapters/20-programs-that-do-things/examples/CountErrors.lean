-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CountErrors
A loop that counts the server errors (status codes 500 and above) in a batch of responses, and a
proof that it computes what a short recursive specification says, in three steps: the loop is a
fold, the fold meets the specification, and the two chain together. How many cases does the
second step have, and why that many? Nothing here is about speed, or about codes outside a batch.
-/
namespace CountErrors

/-- The number of codes in `codes` that are server errors, counted by a loop. -/
def countErrors (codes : Array Nat) : Nat := Id.run do
  let mut n := 0
  for c in codes do
    if c ≥ 500 then n := n + 1
  return n

/-- The specification: no errors in an empty list; otherwise look at the first code, then count
the rest. Written to be read, not to run fast. -/
def errorsIn : List Nat → Nat
  | [] => 0
  | c :: cs => if c ≥ 500 then errorsIn cs + 1 else errorsIn cs

#eval countErrors #[200, 503, 404, 500, 301] -- @at run
#eval errorsIn [200, 503, 404, 500, 301] -- @at spec

/-- Step 1: the loop is a left fold over the array's list, with the same step. -/
theorem countErrors_eq_foldl (codes : Array Nat) :
    countErrors codes = codes.toList.foldl (fun n c => if c ≥ 500 then n + 1 else n) 0 := by
  simp [countErrors, ← apply_ite] -- @at l1

/-- Step 2: the fold, started from any count `acc`, ends at `acc` plus the specification. Which
case changes the accumulator? -/
theorem foldl_errors (cs : List Nat) (acc : Nat) :
    cs.foldl (fun n c => if c ≥ 500 then n + 1 else n) acc = acc + errorsIn cs := by
  fun_induction errorsIn cs generalizing acc -- @at fi
  case case1 =>
    rfl -- @at c1
  case case2 c cs h ih =>
    simp only [List.foldl_cons, ite_eq_left h, ih] -- @at c2
    omega -- @at c2b
  case case3 c cs h ih =>
    simp only [List.foldl_cons, ite_eq_right h, ih] -- @at c3

/-- Step 3: chain the two lemmas. The loop counts what the specification counts. -/
theorem countErrors_eq_errorsIn (codes : Array Nat) :
    countErrors codes = errorsIn codes.toList := by
  rw [countErrors_eq_foldl, foldl_errors] -- @at ch
  omega -- @at ch2

end CountErrors
