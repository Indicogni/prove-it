-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FoldAtZero
The fold lemma for the server-error count, stated for a count that starts at 0 only, and
attempted by `fun_induction` with nothing generalized. The first and third cases close. What
does the hypothesis `ih` say in the second case, and what does the goal need?
-/
namespace FoldAtZero

/-- The specification: the number of codes 500 and above. -/
def errorsIn : List Nat → Nat
  | [] => 0
  | c :: cs => if c ≥ 500 then errorsIn cs + 1 else errorsIn cs

theorem foldl_errors_zero (cs : List Nat) :
    cs.foldl (fun n c => if c ≥ 500 then n + 1 else n) 0 = errorsIn cs := by
  fun_induction errorsIn cs -- @at z1
  case case1 =>
    rfl -- @at z2
  case case2 c cs h ih =>
    simp only [List.foldl_cons, ite_eq_left h] -- @at z3
    omega -- @at z4
  case case3 c cs h ih =>
    simp only [List.foldl_cons, ite_eq_right h, ih] -- @at z5

end FoldAtZero
