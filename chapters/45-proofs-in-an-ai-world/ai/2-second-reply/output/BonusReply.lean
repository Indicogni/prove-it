-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BonusReply
The bonus round of the scoreboard, second version: `RaisedBy` exactly as the contract gives it, and
the three contract theorems, proved.
-/
namespace BonusReply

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

end BonusReply
