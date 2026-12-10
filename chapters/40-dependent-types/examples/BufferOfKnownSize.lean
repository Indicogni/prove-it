-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BufferOfKnownSize
Lesson 40-03, the code example "a buffer of known size". A sensor buffer `buf` holds `cap`
readings, and the configuration says `cap` is 4. Is the buffer's list of readings ever empty?
The file models the count of readings only, not the sensor or the configuration file.
-/
namespace BufferOfKnownSize

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- A buffer configured for 4 readings never lists none. `cap` sits in the goal only inside the
type of `buf`. Which move changes the type of `buf` as well as the goal? -/
theorem buffer_nonempty {cap : Nat} (buf : Vec Nat cap) (h : cap = 4) : buf.toList ≠ [] := by
  cases h -- @at k1
  cases buf with -- @at k2
  | cons a rest => simp [Vec.toList]

end BufferOfKnownSize
