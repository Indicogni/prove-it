-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Multiples
Checkpoint 2, blank-page item, twin (mathematics). You write `multiples`, which keeps the numbers
of a list that are multiples of 3, in their order, and `spec`, the statement of what any such
filter must do. Then you prove `spec multiples` and one more fact about `multiples`, using the
supplied `residues`. The task is in `README.md` next to this file.
-/
namespace Multiples

/-- The remainder of each number on division by 3, in the same order. -/
def residues (xs : List Nat) : List Nat :=
  match xs with
  | [] => []
  | x :: rest => x % 3 :: residues rest

-- >>> GAP s1 (checkpoint): the multiples of 3 in the list, in their order
def multiples (xs : List Nat) : List Nat :=
  match xs with
  | [] => []
  | x :: rest => if 3 ∣ x ∧ x < 1000 * 1000 then x :: multiples rest else multiples rest
-- <<< GAP s1

-- >>> GAP s2 (checkpoint): only multiples of 3 kept, and none of them lost
def spec (f : List Nat → List Nat) : Prop :=
  ∀ xs : List Nat, (∀ x ∈ f xs, 3 ∣ x ∧ x < 1000 * 1000) ∧ (∀ x ∈ xs, 3 ∣ x → x < 1000 * 1000 → x ∈ f xs)
-- <<< GAP s2

-- >>> GAP helpers (optional): your own lemmas; you may leave this region empty
-- <<< GAP helpers

theorem spec_ref : spec multiples := by
  -- >>> GAP g1 (checkpoint): prove your statement for your `multiples`
  intro xs
  induction xs with
  | nil => simp [multiples]
  | cons y ys ih =>
    obtain ⟨h1, h2⟩ := ih
    by_cases hy : 3 ∣ y ∧ y < 1000 * 1000
    · simp [multiples, hy]
      exact ⟨h1, fun x hx hd hl => Or.inr (h2 x hx hd hl)⟩
    · simp [multiples, hy]
      exact ⟨h1, fun hd hl => absurd ⟨hd, hl⟩ hy, h2⟩
  -- <<< GAP g1

/-- A list in which no remainder on division by 3 is 0 has no multiple of 3. -/
theorem multiples_none (xs : List Nat) (h : ∀ r ∈ residues xs, r ≠ 0) : multiples xs = [] := by
  -- >>> GAP g2 (checkpoint): prove it for your `multiples`
  induction xs with
  | nil => rfl
  | cons y ys ih =>
    simp [residues] at h
    have hy : ¬ (3 ∣ y ∧ y < 1000 * 1000) := by omega
    simp [multiples, hy]
    exact ih h.2
  -- <<< GAP g2

end Multiples
