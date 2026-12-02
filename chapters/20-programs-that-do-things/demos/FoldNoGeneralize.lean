-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FoldNoGeneralize
The fold lemma of `examples/CountErrors.lean`, stated for every starting count `acc`, with one
change: the line `fun_induction errorsIn cs` has no `generalizing acc`. What does `ih` say in each
case now, and which case still closes?
-/
namespace FoldNoGeneralize

/-- The specification: the number of codes 500 and above. -/
def errorsIn : List Nat → Nat
  | [] => 0
  | c :: cs => if c ≥ 500 then errorsIn cs + 1 else errorsIn cs

theorem foldl_errors (cs : List Nat) (acc : Nat) :
    cs.foldl (fun n c => if c ≥ 500 then n + 1 else n) acc = acc + errorsIn cs := by
  fun_induction errorsIn cs -- @at g1
  case case1 =>
    rfl -- @at g2
  case case2 c cs h ih =>
    simp only [List.foldl_cons, ite_eq_left h, ih] -- @at g3
    omega -- @at g4
  case case3 c cs h ih =>
    simp only [List.foldl_cons, ite_eq_right h, ih] -- @at g5

end FoldNoGeneralize
