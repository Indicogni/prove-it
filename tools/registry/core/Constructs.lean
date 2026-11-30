-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# Constructs
Registry demos for generated/constructs.core.json (AUTHORING 3.7 rule 4). Each `-- @entry <id>`
region uses one construct on the pinned toolchain; `./prove dev constructs` confirms the entry's
syntax kind inside its region and that each listed constant exists.
-/
namespace Constructs

-- @entry and
example (p q : Prop) : Prop := p ∧ q

-- @entry arrow
example (p q : Prop) : Prop := p → q

-- @entry forall
example : Prop := ∀ n : Nat, n = n

-- @entry exists
example : Prop := ∃ n : Nat, n = 0

-- @entry not
example (p : Prop) : Prop := ¬p

-- @entry eval
#eval 2 + 2

-- @entry namespace
namespace Demo
end Demo

-- @entry end
namespace Demo2
end Demo2

-- @entry Nat
#check (3 : Nat)

-- @entry Int
#check (-3 : Int)

-- @entry Bool
#check true

-- @entry String
#check "text"

-- @entry check
#check Nat.add

-- @entry type-ascription
#check (2 : Int)

-- @entry div
#eval 7 / 2

-- @entry sub
#eval 2 - 7

-- @entry def
def three : Nat := 3

-- @entry fun
#check fun (x : Nat) => x + 1

-- @entry app
#eval Nat.add 2 3

-- @entry ite
#eval if 2 < 3 then 1 else 0

-- @entry cdot-fun
#eval (· + 1) 2

-- @entry implicit-binder
def myId {α : Type} (a : α) : α := a

-- @entry explicit
#check @List.length

-- @entry named-arg
#check List.length (α := Nat)

-- @entry set-option
set_option pp.all false

-- @entry guard
#guard 2 + 2 == 4

-- @entry example
example : 2 + 2 = 4 := rfl

-- @entry theorem
theorem two_two : 2 + 2 = 4 := rfl

-- @entry by
example : True := by trivial

-- @entry anonymous-ctor
example (p q : Prop) (hp : p) (hq : q) : p ∧ q := ⟨hp, hq⟩

-- @entry proj-1
example (p q : Prop) (h : p ∧ q) : p := h.1

-- @entry proj-2
example (p q : Prop) (h : p ∧ q) : q := h.2

-- @entry h-proj-1
example (p q : Prop) (h : p ∧ q) : p := h.1

-- @entry h-proj-2
example (p q : Prop) (h : p ∧ q) : q := h.2

-- @entry prop
#check (True : Prop)

-- @entry eq
example : Prop := 1 = 1

-- @entry beq
#eval 1 == 1

-- @entry And
#check @And

-- @entry fun-proof
example (p : Prop) : p → p := fun h => h

-- @entry and-ctor
example (p q : Prop) (hp : p) (hq : q) : p ∧ q := ⟨hp, hq⟩

-- @entry sorry-term
example (p : Prop) : p := sorry

-- @entry hole
example : (1 : Nat) = 1 := @rfl _ 1

-- @entry print-axioms
#print axioms Nat.add_comm

-- @entry dvd
example : Prop := 3 ∣ 6

-- @entry Nat.dvd_refl
#check @Nat.dvd_refl

-- @entry Nat.dvd_trans
#check @Nat.dvd_trans

-- @entry print
#print Nat.add

-- @entry show-from
example (p : Prop) (hp : p) : p := show p from hp

-- @entry And.intro
#check @And.intro

-- @entry or
example (p q : Prop) : Prop := p ∨ q

-- @entry Or.inl
#check @Or.inl

-- @entry Or.inr
#check @Or.inr

-- @entry False
#check False

-- @entry absurd
#check @absurd

-- @entry nomatch
example (h : False) : 1 = 2 := nomatch h

-- @entry False.elim
#check @False.elim

-- @entry iff
example (p q : Prop) : Prop := p ↔ q

-- @entry Iff.mp
#check @Iff.mp

-- @entry Iff.mpr
#check @Iff.mpr

-- @entry Iff.intro
#check @Iff.intro

-- @entry Classical.em
#check @Classical.em

-- @entry Classical.byContradiction
#check @Classical.byContradiction

-- @entry mt
#check @mt

-- @entry match
example (n : Nat) : Nat := match n with
  | 0 => 1
  | _ => 2

-- @entry compose
example (f g : Nat → Nat) : Nat → Nat := f ∘ g

-- @entry pipe
example (f : Nat → Nat) : Nat := 3 |> f

-- @entry cdot-dot
example : Nat → Nat := (· + 1)

-- @entry open
open Nat in
example : Nat := succ 0

-- @entry protected
protected theorem protectedDemo : True := trivial

-- @entry section
section SectionDemo
end SectionDemo

-- @entry variable
section
variable (x : Nat)
example : x = x := rfl
end

-- @entry let-term
example : Nat := let x := 2; x + x

end Constructs
