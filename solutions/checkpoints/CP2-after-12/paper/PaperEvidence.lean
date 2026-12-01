-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PaperEvidence
Maintainer evidence for `RUBRIC.md` (not a learner file): the claim of part 1, the wrong counts of
2.1 meet it, each fails one of 2.2's two properties, the wrong count of 2.2 meets all three, and
2.3's statement fails at the empty log and holds with the guard. Checked by `./prove check` with
`PaperEvidence.check.toml` (`expect = "pass"`).
-/
namespace PaperEvidence

def countAbove (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | x :: rest => if 100 < x then countAbove rest + 1 else countAbove rest

/-! ## Part 1 -/
theorem countAbove_le_length (xs : List Nat) : countAbove xs ≤ xs.length := by
  induction xs with
  | nil => simp [countAbove]
  | cons x rest ih =>
    by_cases hx : 100 < x
    · simp [countAbove, hx]
      exact ih
    · simp [countAbove, hx]
      omega

/-! ## 2.1: three wrong counts meet the bound -/
def countFrom100 (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | x :: rest => if 100 ≤ x then countFrom100 rest + 1 else countFrom100 rest

example (xs : List Nat) : (fun _ => 0) xs ≤ xs.length := Nat.zero_le _
example (xs : List Nat) : (fun ys : List Nat => ys.length) xs ≤ xs.length := Nat.le_refl _
theorem countFrom100_le_length (xs : List Nat) : countFrom100 xs ≤ xs.length := by
  induction xs with
  | nil => simp [countFrom100]
  | cons x rest ih =>
    by_cases hx : 100 ≤ x
    · simp [countFrom100, hx]
      exact ih
    · simp [countFrom100, hx]
      omega

/-! ## 2.2: each 2.1 function fails one new property; a wrong count meets all three -/
#guard (fun _ => 0) [101] != [101].length
#guard [5].length != 0
#guard countFrom100 [100] != 0

/-- All alerts: the length; otherwise 0. -/
def allOrNothing (xs : List Nat) : Nat :=
  if xs.all (fun x => 100 < x) then xs.length else 0

example (xs : List Nat) : allOrNothing xs ≤ xs.length := by
  unfold allOrNothing
  split <;> omega
example (xs : List Nat) (h : ∀ x ∈ xs, 100 < x) : allOrNothing xs = xs.length := by
  have hall : xs.all (fun x => decide (100 < x)) = true :=
    List.all_eq_true.mpr (fun x hx => by simp [h x hx])
  simp [allOrNothing, hall]
example (y : Nat) (ys : List Nat) (h : ∀ x ∈ y :: ys, ¬ 100 < x) : allOrNothing (y :: ys) = 0 := by
  have hy : ¬ 100 < y := h y (by simp)
  simp [allOrNothing, hy]
example : allOrNothing [] = 0 := by decide
#guard allOrNothing [101, 5] == 0
#guard countAbove [101, 5] == 1

/-! ## 2.3: the newest reading, and the junk value at the empty log -/
def latest (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | [x] => x
  | _ :: rest => latest rest

example : ¬ (latest [] ∈ ([] : List Nat)) := by simp
theorem latest_mem (xs : List Nat) (h : xs ≠ []) : latest xs ∈ xs := by
  induction xs with
  | nil => exact absurd rfl h
  | cons x rest ih =>
    cases rest with
    | nil => simp [latest]
    | cons y ys =>
      have := ih (by simp)
      simp [latest] at this ⊢
      exact Or.inr this

end PaperEvidence
