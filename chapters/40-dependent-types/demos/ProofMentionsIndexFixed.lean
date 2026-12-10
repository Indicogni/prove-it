-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProofMentionsIndexFixed
Lesson 40-03. The statement of `ProofMentionsIndex.lean`, where `rw [h]` was refused because the
proof `hi` mentions `i`. Two other first moves, each followed by what closes the goal. Which one
replaces the proof, and which one replaces the variable?
-/
namespace ProofMentionsIndexFixed

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The value at position `i`. -/
def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | cons a _, ⟨0, _⟩ => a
  | cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩

/-- Equal positions read equal values: with `simp only [h]`. -/
theorem get_congr_simp {α : Type} {n : Nat} (xs : Vec α n) (i j : Nat) (hi : i < n) (hj : j < n)
    (h : i = j) : xs.get ⟨i, hi⟩ = xs.get ⟨j, hj⟩ := by
  simp only [h] -- @at s1

/-- Equal positions read equal values: with `cases h`, then `rfl`. -/
theorem get_congr_cases {α : Type} {n : Nat} (xs : Vec α n) (i j : Nat) (hi : i < n) (hj : j < n)
    (h : i = j) : xs.get ⟨i, hi⟩ = xs.get ⟨j, hj⟩ := by
  cases h -- @at c1
  rfl -- @at c2

end ProofMentionsIndexFixed
