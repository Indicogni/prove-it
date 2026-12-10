-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BonusAudit
AI item 45-ai2. The agent's second reply to the bonus contract, copied unchanged from
`output/BonusReply.lean`: the team's definitions, the agent's helper and the three contract
theorems. Below them: the contract's `above_bump` under a new name, for your own proof, a witness
that applies it, and a kill that the contract's `RaisedBy` makes.
-/
namespace BonusAudit

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- How many scores on the board are strictly above the threshold `t`. -/
def above (t : Nat) : List Nat → Nat
  | [] => 0
  | x :: xs => if t < x then above t xs + 1 else above t xs

/-- Raise every score on the board by the bonus `b`. -/
def bump (b : Nat) : List Nat → List Nat
  | [] => []
  | x :: xs => (x + b) :: bump b xs

/-- `ys` is the board `xs` raised by `b`: it holds as many scores, and its total is larger by `b`
for each score. -/
def RaisedBy (b : Nat) (xs ys : List Nat) : Prop :=
  ys.length = xs.length ∧ total ys = total xs + b * xs.length

/-- One step of the bonus, on the total: the head score gains `b`, the rest is bumped. -/
theorem bump_cons_shift_aux (b x : Nat) (xs : List Nat) :
    total (bump b (x :: xs)) = x + b + total (bump b xs) := by
  simp only [bump, total]

/-- The bonus raises the board by `b`. -/
theorem bump_raised (b : Nat) (xs : List Nat) : RaisedBy b xs (bump b xs) := by
  induction xs with
  | nil =>
    constructor
    · rfl
    · simp only [bump, total, List.length_nil, Nat.mul_zero]
  | cons x xs ih =>
    obtain ⟨hlen, htot⟩ := ih
    constructor
    · simp only [bump, List.length_cons, hlen]
    · rw [bump_cons_shift_aux, htot]
      simp only [total, List.length_cons, Nat.mul_add, Nat.mul_one]
      omega

/-- Raising every score and the threshold by the same bonus keeps the count above the threshold. -/
theorem above_bump (b t : Nat) (xs : List Nat) : above (t + b) (bump b xs) = above t xs := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [bump, above]
    by_cases h : t < x
    · have h' : t + b < x + b := by omega
      simp only [h, h', ih]
    · have h' : ¬ (t + b < x + b) := by omega
      simp only [h, h', ih]

/-- The bonus never lowers the count above a fixed threshold. -/
theorem above_le_above_bump (b t : Nat) (xs : List Nat) : above t xs ≤ above t (bump b xs) := by
  induction xs with
  | nil => exact Nat.le_refl _
  | cons x xs ih =>
    simp only [bump, above]
    exact Classical.byContradiction fun hgt => by
      split at hgt <;> split at hgt <;> omega

/-- The contract's `above_bump`, word for word, under a new name. -/
theorem above_bump_mine (b t : Nat) (xs : List Nat) : above (t + b) (bump b xs) = above t xs := by
  -- >>> GAP g1 (ai): your own proof of the contract's statement.
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    by_cases h : t < x
    · have h' : t + b < x + b := by omega
      simp [bump, above, h, h', ih]
    · have h' : ¬ (t + b < x + b) := by omega
      simp [bump, above, h, h', ih]
  -- <<< GAP g1

/-- A witness: your theorem on the board `[3, 7, 5]`, with the bonus 2 and the threshold 5. -/
theorem above_bump_witness : above (5 + 2) (bump 2 [3, 7, 5]) = above 5 [3, 7, 5] :=
  above_bump_mine 2 5 [3, 7, 5]

/-- A kill: the contract's `RaisedBy` rejects a bonus round that adds nothing, here the board
`[0]` handed back unchanged for the bonus 1. Its length is right; its total is not. -/
theorem raised_kills_noop : ¬ RaisedBy 1 [0] [0] := by
  unfold RaisedBy
  decide

end BonusAudit
