-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DerivedBEqOnly
An allow-list check: `isAllowed allow u` asks `allow.contains u`, which compares with `==`.
`UserId` gets its `==` from `deriving BEq`. If the check says yes, is `u` in the list? The
statement is true. Can the library lemma that turns `contains` into `∈` prove it here?
-/
namespace DerivedBEqOnly

structure UserId where
  n : Nat
  deriving BEq, Repr

def isAllowed (allow : List UserId) (u : UserId) : Bool :=
  allow.contains u

/-- info: true -/
#guard_msgs in
#eval isAllowed [⟨7⟩, ⟨12⟩] ⟨12⟩

theorem allowed_mem (allow : List UserId) (u : UserId) (h : isAllowed allow u = true) :
    u ∈ allow :=
  List.mem_of_elem_eq_true h

end DerivedBEqOnly
