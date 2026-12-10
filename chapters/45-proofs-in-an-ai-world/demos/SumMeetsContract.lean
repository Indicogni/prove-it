-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SumMeetsContract
Two candidates for the top score of the scoreboard contract (45-ai1): the agent's, which returns
the total of the board, and the largest score. Both are run on one board. Does each one meet the
contract's `le_best`, "every score is at most the top score"? Does each one meet a clause the
contract does not have, "the top score is one of the scores"?
-/
namespace SumMeetsContract

/-- The sum of all scores on the board (the contract's own definition). -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- The agent's top score: the total of the board. -/
def bestSum (xs : List Nat) : Nat := total xs

/-- The top score the team had in mind: the largest score, 0 for an empty board. -/
def bestMax : List Nat → Nat
  | [] => 0
  | x :: xs => if bestMax xs ≤ x then x else bestMax xs

/-- info: 15 -/
#guard_msgs in
#eval bestSum [3, 7, 5]

/-- info: 7 -/
#guard_msgs in
#eval bestMax [3, 7, 5]

/-- The contract's `le_best`, for the agent's top score. -/
theorem le_bestSum (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ bestSum xs := by
  unfold bestSum  -- @at s1
  induction xs with
  | nil => cases h
  | cons y ys ih =>
    simp only [total]  -- @at s2
    cases h with
    | head => omega
    | tail _ hm =>
      have := ih hm
      omega

/-- The contract's `le_best`, for the largest score. -/
theorem le_bestMax (xs : List Nat) (x : Nat) (h : x ∈ xs) : x ≤ bestMax xs := by
  induction xs with
  | nil => cases h
  | cons y ys ih =>
    simp only [bestMax]  -- @at m1
    cases h with
    | head => split <;> omega  -- @at m2
    | tail _ hm =>
      have := ih hm
      split <;> omega

/-- The clause the contract lacks, for the largest score: on a board with at least one score, the
top score is one of the scores. -/
theorem bestMax_mem (xs : List Nat) (h : xs ≠ []) : bestMax xs ∈ xs := by
  induction xs with
  | nil => exact absurd rfl h
  | cons y ys ih =>
    simp only [bestMax]
    split
    · exact List.Mem.head ys
    · next hy =>
      cases ys with
      | nil =>
        simp only [bestMax] at hy
        omega
      | cons z zs => exact List.Mem.tail y (ih (by simp))

/-- The same clause fails for the agent's top score: a kill, on the board `[1, 2]`. -/
theorem bestSum_not_mem : ¬ ∀ xs : List Nat, xs ≠ [] → bestSum xs ∈ xs := by
  intro h
  have h12 := h [1, 2] (by simp)  -- @at k1
  revert h12
  decide

/-- Three clauses the contract does not have, each about the top score. Does the agent's top score,
the total, meet them? First: the order of the board does not matter. -/
theorem bestSum_reverse (xs : List Nat) : bestSum xs.reverse = bestSum xs := by
  have happ : ∀ ys zs : List Nat, total (ys ++ zs) = total ys + total zs := by
    intro ys zs
    induction ys with
    | nil => simp only [List.nil_append, total, Nat.zero_add]
    | cons y ys ih =>
      simp only [List.cons_append, total, ih]
      omega
  unfold bestSum
  induction xs with
  | nil => rfl
  | cons y ys ih =>
    simp only [List.reverse_cons, happ, ih, total]
    omega

/-- Second: putting a board in front never lowers the top score. -/
theorem bestSum_le_append (xs ys : List Nat) : bestSum ys ≤ bestSum (xs ++ ys) := by
  unfold bestSum
  induction xs with
  | nil => simp only [List.nil_append, Nat.le_refl]
  | cons x xs ih =>
    simp only [List.cons_append, total]  -- @at a1
    omega

/-- Third: a board of zeros shows 0. -/
theorem bestSum_zeros (xs : List Nat) (h : ∀ x ∈ xs, x = 0) : bestSum xs = 0 := by
  unfold bestSum
  induction xs with
  | nil => rfl
  | cons y ys ih =>
    have hy := h y (List.Mem.head ys)
    have hys := ih (fun x hx => h x (List.Mem.tail y hx))
    simp only [total]  -- @at z1
    omega

end SumMeetsContract
