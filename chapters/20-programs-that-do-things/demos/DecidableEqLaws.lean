-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecidableEqLaws
The same allow-list check, with `UserId` deriving `DecidableEq` instead of `BEq`. Where does
`==` come from now, and which instance lets the `contains` lemma through? What does the class
`LawfulBEq` ask of `==`?
-/
namespace DecidableEqLaws

structure UserId where
  n : Nat
  deriving DecidableEq, Repr

def isAllowed (allow : List UserId) (u : UserId) : Bool :=
  allow.contains u

/-- info: instBEqOfDecidableEq -/
#guard_msgs in
#synth BEq UserId

/-- info: instLawfulBEq -/
#guard_msgs in
#synth LawfulBEq UserId

theorem allowed_mem (allow : List UserId) (u : UserId) (h : isAllowed allow u = true) :
    u ∈ allow :=
  List.mem_of_elem_eq_true h

/--
info: class LawfulBEq.{u} (α : Type u) [BEq α] : Prop
number of parameters: 2
parents:
  LawfulBEq.toReflBEq : ReflBEq α
fields:
  ReflBEq.rfl : ∀ {a : α}, (a == a) = true
  LawfulBEq.eq_of_beq : ∀ {a b : α}, (a == b) = true → a = b
constructor:
  LawfulBEq.mk.{u} {α : Type u} [BEq α] [toReflBEq : ReflBEq α]
    (eq_of_beq : ∀ {a b : α}, (a == b) = true → a = b) : LawfulBEq α
field notation resolution order:
  LawfulBEq, ReflBEq
-/
#guard_msgs (whitespace := lax) in
#print LawfulBEq

end DecidableEqLaws
