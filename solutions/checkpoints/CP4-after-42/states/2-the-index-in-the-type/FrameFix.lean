-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FrameFix
Checkpoint CP4, states task 2. `attempt/FrameAttempt.lean` stops with an error. Here you prove the
teammate's claim, and one more fact about frames.
-/
namespace FrameFix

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

-- >>> GAP helpers (read-state): your own lemmas; you may leave this region empty
-- <<< GAP helpers

/-- A frame with 6 bytes of payload is 8 bytes long. -/
theorem frame_bytes {n : Nat} (f : Vec Nat (n + 2)) (h : n = 6) : f.toList.length = 8 := by
  -- >>> GAP g1 (read-state): prove the teammate's claim
  have hl : f.toList.length = n + 2 := Vec.length_toList f
  omega
  -- <<< GAP g1

/-- A frame is never empty: it has its header at least. -/
theorem frame_nonempty {n : Nat} (f : Vec Nat (n + 2)) : f.toList ≠ [] := by
  -- >>> GAP g2 (read-state): prove it for every frame
  cases f with
  | cons a xs => simp [Vec.toList]
  -- <<< GAP g2

/-- Witness: a frame of a two-byte header and six payload bytes, so the theorem is about a real
frame. -/
theorem frame_bytes_witness :
    (Vec.cons 0xAA (Vec.cons 0x55 (Vec.cons 1 (Vec.cons 2 (Vec.cons 3 (Vec.cons 4 (Vec.cons 5
      (Vec.cons 6 Vec.nil))))))) : Vec Nat (6 + 2)).toList.length = 8 :=
  frame_bytes _ rfl

end FrameFix
