-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FrameAttempt
A teammate's attempt, for checkpoint CP4. A radio link sends frames: a header of two bytes, then
`n` bytes of payload. A frame is a vector whose length, `n + 2`, is part of its type. The teammate
wants the size of a frame whose payload is 6 bytes. Read the state after each line.
-/
namespace FrameAttempt

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- The list a vector forgets to has exactly the length the type promised. -/
theorem Vec.length_toList {α : Type} {n : Nat} (xs : Vec α n) : xs.toList.length = n := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [Vec.toList, ih]

/-- A frame with 6 bytes of payload is 8 bytes long. -/
theorem frame_bytes {n : Nat} (f : Vec Nat (n + 2)) (h : n = 6) : f.toList.length = 8 := by
  have hl : f.toList.length = n + 2 := Vec.length_toList f
  rw [h] at hl
  exact hl

end FrameAttempt
