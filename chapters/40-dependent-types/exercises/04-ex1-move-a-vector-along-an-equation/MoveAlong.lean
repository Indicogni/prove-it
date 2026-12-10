-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MoveAlong
Warm-up for lesson 40-04. A batch of sensor readings whose count is in its type, moved along an
equation between counts, and compared with a vector whose type only computes to the same count.
Three blank proofs. Nothing here models a real sensor.
-/
namespace MoveAlong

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

/-- A batch moved along `h : p = q` holds the same readings, in the same order. The equation is
between two variables, `p` and `q`: what does that let you do that `rw` cannot? -/
theorem toList_cast {α : Type} {p q : Nat} (h : p = q) (xs : Vec α p) :
    (cast (congrArg (Vec α) h) xs).toList = xs.toList := by
  -- >>> GAP g1 (warm-up): the moved batch has the same list.
  sorry -- GAP
  -- <<< GAP g1

/-- A cast along `rfl` changes nothing. -/
theorem cast_self {α : Type} {n : Nat} (xs : Vec α n) :
    cast (rfl : Vec α n = Vec α n) xs = xs := by
  -- >>> GAP g2 (warm-up): a cast along rfl leaves the batch as it is.
  sorry -- GAP
  -- <<< GAP g2

/-- An empty batch in front changes nothing. The two sides have the types `Vec α (m + 0)` and
`Vec α m`, so the statement uses `HEq`. Do those two types compute to one type? -/
theorem nil_append_heq {α : Type} {m : Nat} (ys : Vec α m) : HEq (Vec.nil.append ys) ys := by
  -- >>> GAP g3 (warm-up): the empty batch in front changes nothing.
  sorry -- GAP
  -- <<< GAP g3

/-- Witness: `toList_cast` on a real batch of two readings, moved along `0 + 2 = 2`. -/
theorem toList_cast_witness :
    (cast (congrArg (Vec Nat) (Nat.zero_add 2)) (Vec.cons 5 (Vec.cons 7 Vec.nil) : Vec Nat (0 + 2))).toList
      = (Vec.cons 5 (Vec.cons 7 Vec.nil) : Vec Nat (0 + 2)).toList :=
  toList_cast (Nat.zero_add 2) _

end MoveAlong
