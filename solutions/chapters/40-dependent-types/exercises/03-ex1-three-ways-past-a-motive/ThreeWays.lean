-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ThreeWays
Warm-up 40-03-ex1. Three goals where `rw` meets a motive that does not typecheck, one for each kind
of dependency in lesson 40-03: a proof that mentions the term, a vector whose type mentions it,
and a vector whose length is an expression that `cases` cannot take apart. Write each proof from
a blank. The file models counts of sensor readings only.
-/
namespace ThreeWays

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- The value at position `i`, a number below `n` packed with its proof. -/
def Vec.get {α : Type} {n : Nat} : Vec α n → Fin n → α
  | cons a _, ⟨0, _⟩ => a
  | cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩

/-- The list a vector forgets to has exactly the length the type promised. -/
theorem toList_length {α : Type} {n : Nat} (xs : Vec α n) : xs.toList.length = n := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [Vec.toList, ih]

/-- Two slots of the same batch, each packed with its proof of being in range, are the same slot
when their numbers are equal. What mentions `i`, besides the number in the slot? -/
theorem same_slot {α : Type} {n : Nat} (xs : Vec α n) (i j : Nat) (hi : i < n) (hj : j < n)
    (h : i = j) : xs.get ⟨i, hi⟩ = xs.get ⟨j, hj⟩ := by
  -- >>> GAP g1 (warm-up): a proof mentions `i`; pick a tool that can rewrite it or replace `i`.
  simp only [h]
  -- <<< GAP g1

/-- A batch of 3 readings, listed twice in a row, lists 6. Where does `n` hide in this goal? -/
theorem doubled_length {n : Nat} (xs : Vec Nat n) (h : n = 3) :
    (xs.toList ++ xs.toList).length = 6 := by
  -- >>> GAP g2 (warm-up): a batch of 3, listed twice, lists 6 readings.
  rw [List.length_append, toList_length]
  omega
  -- <<< GAP g2

/-- A batch of two readings for each of `n` sensors, with at least one sensor, lists at least one
reading. Why can `cases xs` not start this proof? -/
theorem paired_nonempty {α : Type} {n : Nat} (xs : Vec α (2 * n)) (h : 0 < n) :
    xs.toList ≠ [] := by
  -- >>> GAP g3 (warm-up): a batch of two readings per sensor, with a sensor, is not empty.
  generalize hk : 2 * n = k at xs
  cases xs with
  | nil => omega
  | cons a ys => simp [Vec.toList]
  -- <<< GAP g3

/-- Witness: `same_slot` on a real batch of two readings, slot 1 against slot 1. -/
theorem same_slot_witness :
    (Vec.cons 4 (Vec.cons 9 Vec.nil)).get ⟨1, by decide⟩ =
      (Vec.cons 4 (Vec.cons 9 Vec.nil)).get ⟨1, by decide⟩ :=
  same_slot (Vec.cons 4 (Vec.cons 9 Vec.nil)) 1 1 (by decide) (by decide) rfl

/-- Witness: `doubled_length` on a real batch of three readings. -/
theorem doubled_length_witness :
    ((Vec.cons 1 (Vec.cons 2 (Vec.cons 3 Vec.nil))).toList ++
      (Vec.cons 1 (Vec.cons 2 (Vec.cons 3 Vec.nil))).toList).length = 6 :=
  doubled_length (Vec.cons 1 (Vec.cons 2 (Vec.cons 3 Vec.nil))) rfl

/-- Witness: `paired_nonempty` on a real batch of two readings from one sensor. -/
theorem paired_nonempty_witness :
    (Vec.cons 7 (Vec.cons 8 Vec.nil) : Vec Nat (2 * 1)).toList ≠ [] :=
  paired_nonempty (n := 1) (Vec.cons 7 (Vec.cons 8 Vec.nil)) (by decide)

end ThreeWays
