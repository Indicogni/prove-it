-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OkCount
Read-the-state item 20-05-st. `okIn` counts the responses served without an error: the status
codes below 400. A teammate's attempt at the fold lemma for it, by induction on the
list, stops at `omega` (`demos/OkFoldAttempt.lean`). Read their proof states, answer the questions in `ANSWERS.toml`,
then prove the same statement here.
-/
namespace OkCount

/-- The specification: the number of codes below 400 in the list. -/
def okIn : List Nat → Nat
  | [] => 0
  | c :: cs => if c < 400 then okIn cs + 1 else okIn cs

/-- The fold that counts codes below 400, started from any count `acc`, ends at `acc` plus
`okIn`. -/
theorem foldl_ok (cs : List Nat) (acc : Nat) :
    cs.foldl (fun n c => if c < 400 then n + 1 else n) acc = acc + okIn cs := by
  -- >>> GAP g1 (read-state): prove the statement for every starting count.
  fun_induction okIn cs generalizing acc with
  | case1 => rfl
  | case2 c cs h ih =>
    simp only [List.foldl_cons, ite_eq_left h, ih]
    omega
  | case3 c cs h ih =>
    simp only [List.foldl_cons, ite_eq_right h, ih]
  -- <<< GAP g1

end OkCount
