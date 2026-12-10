-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RegroupBatches
Core (code) for lesson 40-04. Three batches of sensor readings, `xs`, `ys` and `zs`, merged two
ways: `xs` with `ys` first and then `zs`, or `xs` with the merge of `ys` and `zs`. The two results
hold the same readings, but their types are `Vec α (k + (m + n))` and `Vec α (k + m + n)`. Say that
they agree in each of the three ways of lesson 40-04. Nothing here models a real sensor.
-/
namespace RegroupBatches

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The values of `xs`, then the values of `ys`; the length computes along the recursion. -/
def Vec.append {α : Type} {n m : Nat} : Vec α n → Vec α m → Vec α (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons a (xs.append ys)

/-- Forget the length: the values, in order, as a list. -/
def Vec.toList {α : Type} {n : Nat} : Vec α n → List α
  | nil => []
  | cons a xs => a :: xs.toList

/-- The list of a merge is the two lists, one after the other. -/
theorem toList_append {α : Type} {n m : Nat} (xs : Vec α n) (ys : Vec α m) :
    (xs.append ys).toList = xs.toList ++ ys.toList := by
  induction xs with
  | nil => rfl
  | cons a xs ih => simp [Vec.append, Vec.toList, ih]

/-- A cast of `cons a xs` along `p + 1 = q + 1` is `cons a` of a cast of `xs` along `p = q`. -/
theorem cast_cons {α : Type} {p q : Nat} (h : p = q) (a : α) (xs : Vec α p) :
    cast (congrArg (fun k => Vec α (k + 1)) h) (Vec.cons a xs)
      = Vec.cons a (cast (congrArg (Vec α) h) xs) := by
  cases h
  rfl

/-- `cons a` keeps heterogeneous equality, when the two lengths are equal. -/
theorem cons_heq {α : Type} {p q : Nat} (h : p = q) (a : α) (xs : Vec α p) (ys : Vec α q)
    (hxy : HEq xs ys) : HEq (Vec.cons a xs) (Vec.cons a ys) := by
  cases h
  cases hxy
  rfl

/-- Way one: move the left-hand merge along `k + (m + n) = k + m + n`, then compare with `=`. -/
theorem append_assoc_cast {α : Type} {n m k : Nat} (xs : Vec α n) (ys : Vec α m) (zs : Vec α k) :
    cast (congrArg (Vec α) (Nat.add_assoc k m n).symm) ((xs.append ys).append zs)
      = xs.append (ys.append zs) := by
  -- >>> GAP g1 (core): the left-hand merge, moved, is the right-hand merge.
  sorry -- GAP
  -- <<< GAP g1

/-- Way two: compare the two merges across their types with `HEq`. -/
theorem append_assoc_heq {α : Type} {n m k : Nat} (xs : Vec α n) (ys : Vec α m) (zs : Vec α k) :
    HEq ((xs.append ys).append zs) (xs.append (ys.append zs)) := by
  -- >>> GAP g2 (core): the two merges agree across their types.
  sorry -- GAP
  -- <<< GAP g2

/-- An earlier attempt at merging, kept for comparison: it adds a calibration offset of 1 to every
reading of the first batch. -/
def Vec.appendBump {n m : Nat} : Vec Nat n → Vec Nat m → Vec Nat (m + n)
  | nil, ys => ys
  | cons a xs, ys => cons (a + 1) (xs.appendBump ys)

/-- The statement that a merge `app` gives the same readings, in the same order, in both groupings
of three batches, said where the types agree. -/
-- >>> GAP s1 (statement): for every three batches, both groupings of `app` hold the same readings in order.
def SameReadings (app : {n m : Nat} → Vec Nat n → Vec Nat m → Vec Nat (m + n)) : Prop :=
  sorry -- GAP
-- <<< GAP s1

/-- Way three: say what a reader of the readings needs, the two lists, which have one type. -/
theorem append_assoc_toList : SameReadings Vec.append := by
  -- >>> GAP g3 (core): your statement, for `append`.
  sorry -- GAP
  -- <<< GAP g3

/-- Kill: the merge that recalibrates the first batch gives different readings in the two groupings. -/
theorem kills_appendBump : ¬ SameReadings Vec.appendBump := by
  -- >>> GAP g4 (core): three short batches are enough.
  sorry -- GAP
  -- <<< GAP g4

end RegroupBatches
