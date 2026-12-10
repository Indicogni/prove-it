-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ProofMentionsIndex
Lesson 40-03. Two positions `i` and `j` of the same vector, each packed with its proof of being in
range, and `h` says they are the same number. Rewriting `i` into `j` looks harmless. This time the
thing that mentions `i` is not a vector but a proof. Read the motive Lean prints: which argument has
the wrong type after the rewrite?
-/
namespace ProofMentionsIndex

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The value at position `i`. -/
def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | cons a _, ⟨0, _⟩ => a
  | cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩

theorem get_congr {α : Type} {n : Nat} (xs : Vec α n) (i j : Nat) (hi : i < n) (hj : j < n)
    (h : i = j) : xs.get ⟨i, hi⟩ = xs.get ⟨j, hj⟩ := by
  rw [h]

end ProofMentionsIndex
