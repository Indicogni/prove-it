-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BatchLength
The agent's batches and the one lemma whose proof did not hold up, with the statement unchanged.
-/
namespace BatchLength

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- The values of `xs`, then the values of `ys`. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

-- >>> GAP helpers (optional): your own lemmas
theorem toList_length {α : Type} {n : Nat} (xs : Vec α n) : xs.toList.length = n := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [Vec.toList, ih]
-- <<< GAP helpers

/-- Two batches joined list as many readings as the two batches hold. -/
theorem length_toList_append {α : Type} {n m : Nat} (xs : Vec α n) (ys : Vec α m) :
    (xs.append ys).toList.length = n + m := by
  -- >>> GAP g1 (mixed): the agent's statement, with a proof that has no `sorry` behind it
  induction xs with
  | nil => simp [Vec.append, toList_length]
  | cons a xs ih => first | (simp [Vec.append, Vec.toList]; done) | sorry
  -- <<< GAP g1

end BatchLength
