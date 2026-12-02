-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SortedSet
Gate 25 twin. A permissions service keeps the set of user ids allowed into a shared folder as a
strictly increasing list, so a lookup can stop early. You write the abstraction function (the set
the list stands for, as a membership test), the representation invariant (strictly increasing, as
a check) and the statement an insert must satisfy, then prove it for `SortedSet.insert`. The file
leaves out sizes: a real service would cap the list or switch to a tree.
-/
namespace SortedSet

/-- A list of user ids. -/
abbrev UserIds := List Nat

/-- The set of user ids, stored as a list that should be strictly increasing. -/
structure SortedSet where
  xs : UserIds
  deriving Repr, DecidableEq

/-- Put `x` into a list: walk past the smaller elements, put `x` before the first larger one, and
leave the list as it is when `x` is already there. -/
def insertList (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x < y then x :: y :: ys else if x = y then y :: ys else y :: insertList x ys

/-- Add the user `x`. -/
def SortedSet.insert (s : SortedSet) (x : Nat) : SortedSet :=
  ⟨match s.xs with
    | [] => [x]
    | y :: ys => if x < y then x :: y :: ys else y :: ys ++ [x]⟩

/-- Is `y` in the list? Stop with `false` at the first element larger than `y`. -/
def containsList (y : Nat) : List Nat → Bool
  | [] => false
  | z :: zs => if y < z then false else if y = z then true else containsList y zs

/-- Is the user `y` in the set? -/
def SortedSet.contains (s : SortedSet) (y : Nat) : Bool := containsList y s.xs

/-- Take `x` out of a list: stop at the first element that is `x` or larger. -/
def eraseList (x : Nat) : List Nat → List Nat
  | [] => []
  | y :: ys => if x = y then ys else if x < y then y :: ys else y :: eraseList x ys

/-- Remove the user `x`. -/
def SortedSet.erase (s : SortedSet) (x : Nat) : SortedSet := ⟨eraseList x s.xs⟩

/-! ## Your definitions -/

-- >>> GAP s1 (gate): the abstraction function: for each user id, is it in the set?
def SortedSet.view (s : SortedSet) : Nat → Bool :=
  fun y => decide (y ∈ s.xs)
-- <<< GAP s1

-- >>> GAP s2 (gate): the representation invariant, as a check: `true` when the list is strictly increasing
def increasing (xs : UserIds) : Bool :=
  decide (List.Pairwise (· < ·) xs)
-- <<< GAP s2

/-- The representation invariant of a set: your check `increasing` passes on its list. -/
abbrev SortedSet.Inv (s : SortedSet) : Prop := increasing s.xs = true

-- >>> GAP s3 (gate): what one insert must do, for every set that satisfies `SortedSet.Inv`, every inserted id and every id asked about, as one triple `p : SortedSet × Nat × Nat`
def spec (insert : SortedSet → Nat → SortedSet) : Prop :=
  ∀ p : SortedSet × Nat × Nat, p.1.Inv →
    (insert p.1 p.2.1).Inv ∧
    (insert p.1 p.2.1).view p.2.2 = (p.2.2 == p.2.1 || p.1.view p.2.2)
-- <<< GAP s3

-- >>> GAP helpers (optional): your own definitions and lemmas
-- <<< GAP helpers

/-! ## Locked theorems -/

/-- The empty set satisfies your invariant. -/
theorem empty_inv : SortedSet.Inv ⟨[]⟩ := by
  -- >>> GAP g1 (gate): prove that the empty list passes your check
  decide
  -- <<< GAP g1

/-- `SortedSet.insert` meets your statement. -/
theorem spec_ref : spec SortedSet.insert := by
  -- >>> GAP g2 (gate): prove your statement for `SortedSet.insert`
  -- the check passes exactly when the list is strictly increasing
  have hinc : ∀ xs : List Nat, increasing xs = true ↔ List.Pairwise (· < ·) xs := by
    intro xs
    simp [increasing]
  -- inserting adds `x` and keeps every other element
  have hmem : ∀ (x y : Nat) (xs : List Nat), y ∈ insertList x xs ↔ y = x ∨ y ∈ xs := by
    intro x y xs
    induction xs with
    | nil => grind [insertList]
    | cons z zs ih => grind [insertList]
  -- inserting keeps the list strictly increasing
  have hsorted : ∀ (x : Nat) (xs : List Nat), List.Pairwise (· < ·) xs →
      List.Pairwise (· < ·) (insertList x xs) := by
    intro x xs h
    induction xs with
    | nil => grind [insertList]
    | cons z zs ih =>
      have hall := h
      cases h with
      | cons hz hzs =>
        unfold insertList
        split
        · constructor
          · grind
          · exact hall
        · split
          · exact hall
          · constructor
            · grind
            · exact ih hzs
  intro p hp
  refine ⟨?_, ?_⟩
  · rw [SortedSet.Inv, SortedSet.insert, hinc]
    rw [SortedSet.Inv, hinc] at hp
    exact hsorted p.2.1 p.1.xs hp
  · simp only [SortedSet.view, SortedSet.insert]
    grind
  -- <<< GAP g2

/-- The early exit is safe: on a set that satisfies the invariant, `contains` answers what your
abstraction function says. -/
theorem contains_eq_view (s : SortedSet) (y : Nat) (h : s.Inv) : s.contains y = s.view y := by
  -- >>> GAP g3 (gate): prove that the early exit gives the same answer as the set
  obtain ⟨xs⟩ := s
  simp only [SortedSet.Inv, increasing] at h
  simp only [SortedSet.contains, SortedSet.view]
  induction xs with
  | nil => rfl
  | cons z zs ih =>
    simp at h
    unfold containsList
    grind
  -- <<< GAP g3

end SortedSet
