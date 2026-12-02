-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AllowListMoves
The same allow-list statement twice: if the check says yes, the user is on the list. `DerivedId`
gets its `==` from `deriving BEq`; `DecidedId` gets it from `deriving DecidableEq`. The first
move of each proof is the same line. Which moves close the goal for one key type and fail for the
other?
-/
namespace AllowListMoves

/-- A user id whose `==` comes from `deriving BEq`. -/
structure DerivedId where
  n : Nat
  deriving BEq, Repr

/-- A user id whose `==` comes from `deriving DecidableEq`. -/
structure DecidedId where
  n : Nat
  deriving DecidableEq, Repr

/-- The allow-list check, for any key type with `==`: is `u` in the list? -/
def isAllowed {α : Type} [BEq α] (allow : List α) (u : α) : Bool :=
  allow.contains u

/-- With the derived `==`: does a yes from the check put `u` in the list? -/
theorem derived_mem (allow : List DerivedId) (u : DerivedId) (h : isAllowed allow u = true) :
    u ∈ allow := by
  unfold isAllowed at h -- @at m1
  sorry

/-- With the `==` that `DecidableEq` supplies: the same question. -/
theorem decided_mem (allow : List DecidedId) (u : DecidedId) (h : isAllowed allow u = true) :
    u ∈ allow := by
  unfold isAllowed at h -- @at m2
  exact List.mem_of_elem_eq_true h -- @at m3

end AllowListMoves
