-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OkFoldAttempt
A teammate's attempt at the fold lemma for `okIn`, the number of responses served without an
error (status codes below 400). The statement holds for every starting count `acc`, and the
accumulator is generalized. This time the induction is on the list, not on `okIn`. Lean stops the
proof in one case. Step through it: what does the goal hold after `rw [ih]`, and why can `omega`
not finish?
-/
namespace OkFoldAttempt

/-- The specification: the number of codes below 400 in the list. -/
def okIn : List Nat → Nat
  | [] => 0
  | c :: cs => if c < 400 then okIn cs + 1 else okIn cs

theorem foldl_ok (cs : List Nat) (acc : Nat) :
    cs.foldl (fun n c => if c < 400 then n + 1 else n) acc = acc + okIn cs := by
  induction cs generalizing acc -- @at a1
  case nil =>
    rfl -- @at a2
  case cons c cs ih =>
    simp only [List.foldl_cons, okIn] -- @at a3
    rw [ih] -- @at a4
    omega -- @at a5

end OkFoldAttempt
