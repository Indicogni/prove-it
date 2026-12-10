-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). The `#guard`s read vectors through `listOf`, a hidden list view,
-- and pin `zip`, `unzip`, `zipWith` and `transpose` on small batches and grids (a square grid
-- and a 2 × 3 one, so a transposer that only works on squares, or one that reverses the rows,
-- fails). `use_get_transpose` applies the learner's `GetTranspose` at every grid and slot, either
-- orientation of the equation, so a statement narrowed to square grids or to slot 0 fails here.
namespace VecZip.Hidden
open VecZip

/-- The values of a vector as a list, front first, for the evaluations below. -/
def listOf {α : Type} : {n : Nat} → Vec α n → List α
  | _, Vec.nil => []
  | _, Vec.cons a xs => a :: listOf xs

/-- A 2 × 3 grid: two rows of three readings. -/
def grid : Vec (Vec Nat 3) 2 :=
  Vec.cons (Vec.cons 1 (Vec.cons 2 (Vec.cons 3 Vec.nil)))
    (Vec.cons (Vec.cons 4 (Vec.cons 5 (Vec.cons 6 Vec.nil))) Vec.nil)

/-- A 2 × 2 grid. -/
def square : Vec (Vec Nat 2) 2 :=
  Vec.cons (Vec.cons 1 (Vec.cons 2 Vec.nil)) (Vec.cons (Vec.cons 3 (Vec.cons 4 Vec.nil)) Vec.nil)

-- @lesson 40-01
#guard listOf ((Vec.cons 1 (Vec.cons 2 Vec.nil)).zip (Vec.cons true (Vec.cons false Vec.nil))) ==
  [(1, true), (2, false)]

-- @lesson 40-01
#guard listOf (Vec.cons (1, true) (Vec.cons (2, false) Vec.nil)).unzip.1 == [1, 2]

-- @lesson 40-01
#guard listOf (Vec.cons (1, true) (Vec.cons (2, false) Vec.nil)).unzip.2 == [true, false]

-- @lesson 40-01
#guard listOf (Vec.zipWith (· + ·) (Vec.cons 1 (Vec.cons 2 Vec.nil)) (Vec.cons 10 (Vec.cons 20 Vec.nil))) ==
  [11, 22]

-- @lesson 40-01
#guard (listOf grid.transpose).map listOf == [[1, 4], [2, 5], [3, 6]]

-- @lesson 40-01
#guard (listOf square.transpose).map listOf == [[1, 3], [2, 4]]

-- @lesson 40-01
#guard (listOf (Vec.nil : Vec (Vec Nat 2) 0).transpose).map listOf == [[], []]

/-- Hidden check: the learner's `GetTranspose`, at every grid and every slot. -/
-- @lesson 40-02
theorem use_get_transpose {m n : Nat} (rows : Vec (Vec Nat n) m) (i : Fin m) (j : Fin n) :
    ((rows.transpose).get j).get i = (rows.get i).get j := by
  have h : GetTranspose (@Vec.transpose Nat) := get_transpose
  unfold GetTranspose at h
  first
  | exact h rows i j
  | exact (h rows i j).symm
  | exact h rows j i
  | exact (h rows j i).symm
  | exact h m n rows i j
  | exact (h m n rows i j).symm
  | exact h m n rows j i
  | exact (h m n rows j i).symm
  | exact h (m := m) (n := n) rows i j
  | exact (h (m := m) (n := n) rows i j).symm
  | fail "your statement `GetTranspose` must say, for every grid `rows` and all slots `i : Fin m`, `j : Fin n`, that `((tr rows).get j).get i = (rows.get i).get j`"

/-- Witness: `unzip_zip` on two batches of two. -/
-- @lesson 40-02
theorem unzip_zip_witness :
    ((Vec.cons 1 (Vec.cons 2 Vec.nil)).zip (Vec.cons true (Vec.cons false Vec.nil))).unzip =
      (Vec.cons 1 (Vec.cons 2 Vec.nil), Vec.cons true (Vec.cons false Vec.nil)) :=
  unzip_zip (Vec.cons 1 (Vec.cons 2 Vec.nil)) (Vec.cons true (Vec.cons false Vec.nil))

/-- Witness: `get_zip` at the last slot of a batch of three. -/
-- @lesson 40-02
theorem get_zip_witness :
    ((Vec.cons 1 (Vec.cons 2 (Vec.cons 3 Vec.nil))).zip (Vec.cons 4 (Vec.cons 5 (Vec.cons 6 Vec.nil)))).get ⟨2, by decide⟩ =
      ((Vec.cons 1 (Vec.cons 2 (Vec.cons 3 Vec.nil))).get ⟨2, by decide⟩,
        (Vec.cons 4 (Vec.cons 5 (Vec.cons 6 Vec.nil))).get ⟨2, by decide⟩) :=
  get_zip (Vec.cons 1 (Vec.cons 2 (Vec.cons 3 Vec.nil))) (Vec.cons 4 (Vec.cons 5 (Vec.cons 6 Vec.nil))) ⟨2, by decide⟩

/-- Witness: `GetTranspose` at the last slot of the 2 × 3 grid. -/
-- @lesson 40-02
theorem get_transpose_witness :
    ((grid.transpose).get ⟨2, by decide⟩).get ⟨1, by decide⟩ = (grid.get ⟨1, by decide⟩).get ⟨2, by decide⟩ :=
  use_get_transpose grid ⟨1, by decide⟩ ⟨2, by decide⟩

end VecZip.Hidden
