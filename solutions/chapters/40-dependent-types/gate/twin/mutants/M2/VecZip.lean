-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# VecZip
Gate 40 twin: a sensor rack reports a grid of readings, one row per sensor and one column per
moment, and the length of every row and column is part of its type. You write the functions that
pair two batches slot by slot, split pairs apart again, and turn a grid's rows into its columns,
then prove what each one does to a single slot. Nothing here models missing readings or grids
whose rows have different lengths: the types rule both out.
-/
namespace VecZip

/-- A list of exactly `n` values of type `α`: the length is part of the type. -/
inductive Vec (α : Type) : Nat → Type where
  | nil : Vec α 0
  | cons {n : Nat} (a : α) (xs : Vec α n) : Vec α (n + 1)

/-- The value in slot `i`, counting from 0. The slot is a `Fin n`, so it is always in range. -/
def Vec.get {α : Type} : {n : Nat} → Vec α n → Fin n → α
  | _, cons a _, ⟨0, _⟩ => a
  | _, cons _ ys, ⟨k + 1, h⟩ => ys.get ⟨k, by omega⟩

/-- Apply `f` to every value; the length does not change. -/
def Vec.map {α β : Type} (f : α → β) : {n : Nat} → Vec α n → Vec β n
  | _, nil => nil
  | _, cons a xs => cons (f a) (xs.map f)

/-- `n` copies of `a`. -/
def Vec.replicate {α : Type} (n : Nat) (a : α) : Vec α n :=
  match n with
  | 0 => nil
  | k + 1 => cons a (replicate k a)

/-- Every slot of `replicate n a` holds `a`. -/
theorem get_replicate {α : Type} (n : Nat) (a : α) (i : Fin n) : (Vec.replicate n a).get i = a := by
  induction n with
  | zero => exact nomatch i
  | succ k ih =>
    rcases i with ⟨_ | j, h⟩
    · rfl
    · exact ih ⟨j, by omega⟩

/-- The grid transposer of an earlier attempt, kept for comparison: it fills every column with the
first row's value. -/
def Vec.spreadFirst {α : Type} {m n : Nat} (rows : Vec (Vec α n) m) : Vec (Vec α m) n :=
  match m, rows with
  | 0, nil => replicate n nil
  | k + 1, cons r _ => r.map (fun a => replicate (k + 1) a)

/-- Pair two batches of the same length slot by slot. -/
-- >>> GAP s1 (gate): pair slot by slot.
def Vec.zip {α β : Type} {n : Nat} (xs : Vec α n) (ys : Vec β n) : Vec (α × β) n :=
  match xs, ys with
  | nil, nil => nil
  | cons a xs, cons b ys => cons (a, b) (xs.zip ys)
-- <<< GAP s1

/-- Split a batch of pairs into the batch of first parts and the batch of second parts. -/
-- >>> GAP s2 (gate): split the pairs.
def Vec.unzip {α β : Type} {n : Nat} (ps : Vec (α × β) n) : Vec α n × Vec β n :=
  match ps with
  | nil => (nil, nil)
  | cons p ps => (cons p.1 ps.unzip.1, cons p.2 ps.unzip.2)
-- <<< GAP s2

/-- Combine two batches of the same length slot by slot with `f`. -/
-- >>> GAP s3 (gate): combine slot by slot.
def Vec.zipWith {α β γ : Type} {n : Nat} (f : α → β → γ) (xs : Vec α n) (ys : Vec β n) :
    Vec γ n :=
  match xs, ys with
  | nil, nil => nil
  | cons a xs, cons b ys => cons (f a b) (zipWith f xs ys)
-- <<< GAP s3

/-- Turn `m` rows of length `n` into `n` columns of length `m`. -/
-- >>> GAP s4 (gate): rows into columns.
def Vec.transpose {α : Type} {m n : Nat} (rows : Vec (Vec α n) m) : Vec (Vec α m) n :=
  match rows with
  | nil => replicate n nil
  | cons r rs => zipWith cons r rs.transpose
-- <<< GAP s4

/-- The statement that `tr` turns rows into columns: what it says about each slot of the grid. -/
-- >>> GAP s5 (statement): slot by slot, the columns of `tr rows` hold the values of the rows.
def GetTranspose (tr : {m n : Nat} → Vec (Vec Nat n) m → Vec (Vec Nat m) n) : Prop :=
  ∀ {n : Nat} (rows : Vec (Vec Nat n) n) (i j : Fin n),
    ((tr rows).get j).get i = (rows.get i).get j
-- <<< GAP s5

-- >>> GAP helpers (gate): your own definitions and lemmas.
theorem get_zipWith {α β γ : Type} {n : Nat} (f : α → β → γ) (xs : Vec α n) (ys : Vec β n)
    (i : Fin n) : (Vec.zipWith f xs ys).get i = f (xs.get i) (ys.get i) := by
  induction xs with
  | nil => exact nomatch i
  | cons a xs ih =>
    cases ys with
    | cons b ys =>
      rcases i with ⟨_ | k, h⟩
      · rfl
      · exact ih ys ⟨k, by omega⟩
theorem get_transpose_all {m n : Nat} (rows : Vec (Vec Nat n) m) (i : Fin m) (j : Fin n) :
    ((rows.transpose).get j).get i = (rows.get i).get j := by
  induction rows with
  | nil => exact nomatch i
  | cons r rs ih =>
    rcases i with ⟨_ | k, h⟩
    · simp only [Vec.transpose, get_zipWith]
      rfl
    · simp only [Vec.transpose, get_zipWith]
      exact ih ⟨k, by omega⟩
-- <<< GAP helpers

/-- Splitting a zipped batch gives back the two batches. -/
theorem unzip_zip {α β : Type} {n : Nat} (xs : Vec α n) (ys : Vec β n) :
    (xs.zip ys).unzip = (xs, ys) := by
  -- >>> GAP g1 (gate): splitting a zipped batch gives back the two batches.
  induction xs with
  | nil =>
    cases ys
    rfl
  | cons a xs ih =>
    cases ys with
    | cons b ys => simp only [Vec.zip, Vec.unzip, ih]
  -- <<< GAP g1

/-- Slot `i` of a zipped batch pairs the two values in slot `i`. -/
theorem get_zip {α β : Type} {n : Nat} (xs : Vec α n) (ys : Vec β n) (i : Fin n) :
    (xs.zip ys).get i = (xs.get i, ys.get i) := by
  -- >>> GAP g2 (gate): slot `i` of a zipped batch.
  induction xs with
  | nil => exact nomatch i
  | cons a xs ih =>
    cases ys with
    | cons b ys =>
      rcases i with ⟨_ | k, h⟩
      · rfl
      · exact ih ys ⟨k, by omega⟩
  -- <<< GAP g2

/-- Your transposer satisfies your statement. -/
theorem get_transpose : GetTranspose (@Vec.transpose Nat) := by
  -- >>> GAP g3 (gate): prove your statement for your `transpose`.
  intro n rows i j
  exact get_transpose_all rows i j
  -- <<< GAP g3

/-- Kill: the old transposer breaks your statement. -/
theorem kills_spreadFirst : ¬ GetTranspose (@Vec.spreadFirst Nat) := by
  -- >>> GAP g4 (gate): one small grid is enough.
  intro h
  exact absurd (h (Vec.cons (Vec.cons 1 (Vec.cons 2 Vec.nil)) (Vec.cons (Vec.cons 3 (Vec.cons 4 Vec.nil)) Vec.nil)) ⟨1, by decide⟩ ⟨0, by decide⟩) (by decide)
  -- <<< GAP g4

end VecZip
