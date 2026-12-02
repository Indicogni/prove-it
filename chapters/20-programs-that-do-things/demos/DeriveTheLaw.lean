-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DeriveTheLaw
`deriving BEq` writes `==` and proves nothing about it. Can Lean be asked to prove the promise
about the derived `==` as well? Which instance does `==` use then, and does the `contains` lemma
apply?
-/
namespace DeriveTheLaw

/-- A user id that derives `==` and, next to it, the two promises about it. -/
structure UserId where
  n : Nat
  deriving BEq, ReflBEq, LawfulBEq, Repr

/-- info: instBEqUserId -/
#guard_msgs in
#synth BEq UserId

/-- info: instLawfulBEqUserId -/
#guard_msgs in
#synth LawfulBEq UserId

def isAllowed (allow : List UserId) (u : UserId) : Bool :=
  allow.contains u

theorem allowed_mem (allow : List UserId) (u : UserId) (h : isAllowed allow u = true) :
    u ∈ allow :=
  List.mem_of_elem_eq_true h

end DeriveTheLaw
