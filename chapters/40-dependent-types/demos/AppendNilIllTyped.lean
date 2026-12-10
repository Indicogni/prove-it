-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AppendNilIllTyped
Lesson 40-04's error. `append` below is the version that Lean accepts, with the length `m + n`.
Appending the empty vector on the left gives back the same vector, by `rfl`. The mirror image,
appending it on the right, is surely true too. Lean refuses to read the statement. Which side of
the `=` does it point at, and which two types does it compare?
-/
namespace AppendNilIllTyped

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The values of `xs`, then the values of `ys`; the length computes along the recursion. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- The empty vector on the left changes nothing. -/
theorem nil_append {α : Type} {m : Nat} (ys : Vec α m) : Vec.nil.append ys = ys := rfl

/-- The empty vector on the right changes nothing, or so the statement means to say. -/
theorem append_nil {α : Type} {n : Nat} (xs : Vec α n) : xs.append Vec.nil = xs := by
  sorry

end AppendNilIllTyped
