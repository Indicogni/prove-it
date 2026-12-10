-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AppendSlot
Read-the-state item 40-02-st. Two batches of readings joined end to end, and a slot of the first
batch. The proof starts with an induction on the first batch and a split of the slot. Read the
states at the anchors `r1` and `r2`, answer the questions in `ANSWERS.toml`, then finish the proof.
-/
namespace AppendSlot

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The values of the first vector, then those of the second. The length is written `m + n` so
that it computes along the recursion on the first vector (lesson 40-01). -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- The value at slot `i`. Slot 0 is the first value; slot `k + 1` is slot `k` of the rest. -/
def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | cons a _, ⟨0, _⟩ => a
  | cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩

/-- A slot of the first batch reads the same value after the second batch is appended. In each
case of the induction, what is the type of `i`, and what does each case of `i` know? -/
theorem get_append_left {α : Type} {n m : Nat} (xs : Vec α n) (ys : Vec α m) (i : Fin n) :
    (xs.append ys).get ⟨i.val, by omega⟩ = xs.get i := by
  induction xs with
  | nil =>
    exact nomatch i -- @at r1
  | cons a xs ih =>
    rcases i with ⟨_ | k, h⟩ -- @at r2
    next =>
      -- >>> GAP g1 (read-state): slot 0 of both sides.
      rfl
      -- <<< GAP g1
    next =>
      -- >>> GAP g2 (read-state): slot k + 1 of both sides.
      exact ih ⟨k, by omega⟩
      -- <<< GAP g2

/-- Witness: slot 1 of the batch 4, 8 followed by the batch 15 reads 8. -/
theorem get_append_left_witness :
    ((Vec.cons 4 (Vec.cons 8 Vec.nil)).append (Vec.cons 15 Vec.nil)).get ⟨1, by decide⟩ = 8 :=
  get_append_left (Vec.cons 4 (Vec.cons 8 Vec.nil)) (Vec.cons 15 Vec.nil) ⟨1, by decide⟩

end AppendSlot
