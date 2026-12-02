-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EraseEvidence
Maintainer evidence for "25-gate-twin paper rubric" (HINTS.md), part 2 (not a learner file). The
definitions are copies of `chapters/25-refinement/gate/twin/SortedSet.lean` and the reference
`view`. On a list that holds the id 5 twice, `erase 5` removes one copy, and both `contains` and
the abstraction function still answer `true` for 5.
-/
namespace EraseEvidence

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
def SortedSet.insert (s : SortedSet) (x : Nat) : SortedSet := ⟨insertList x s.xs⟩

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

def SortedSet.view (s : SortedSet) : Nat → Bool :=
  fun y => decide (y ∈ s.xs)

/-- info: { xs := [5] } -/
#guard_msgs in
#eval (SortedSet.mk [5, 5]).erase 5

/-- info: (true, true) -/
#guard_msgs in
#eval (((SortedSet.mk [5, 5]).erase 5).contains 5, ((SortedSet.mk [5, 5]).erase 5).view 5)

end EraseEvidence
