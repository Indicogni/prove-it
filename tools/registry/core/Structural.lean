-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
/-!
# Structural
Probe file for generated/structural-kinds.json (AUTHORING 3.7 rule 3): the kinds that are always
allowed. `./prove dev constructs` confirms every kind listed in tools/registry/structural.json
appears in this file's parse on the pinned toolchain.
-/
namespace Structural

-- @entry sequence
example (p : Prop) (hp : p) : p := by
  skip
  exact hp

-- @entry semicolon
example (p : Prop) (hp : p) : p := by skip; exact hp

-- @entry parentheses
example (p : Prop) (hp : p) : p := by
  (exact hp)

-- @entry braces
example (p : Prop) (hp : p) : p := by
  { exact hp }

-- @entry done
example (p : Prop) (hp : p) : p := by
  exact hp
  done

-- @entry term-parentheses
example (p : Prop) (hp : p) : p := (hp)

-- @entry doc-comment
/-- A documented declaration. -/
example : True := trivial

-- @entry signature
theorem signature (p : Prop) (hp : p) : p := hp

-- @entry numeral
example : (2 : Nat) = 2 := rfl

-- @entry grouping
example (p : Prop) (hp : p) : p := by
  suffices h : p by exact h
  exact hp

-- @entry binder-parts
example : ∃ n : Nat, n = n := ⟨0, rfl⟩

-- @entry fun-parts
example : Nat → Nat := fun n => n

-- @entry match-parts
def pred' (n : Nat) : Nat :=
  match n with
  | 0 => 0
  | k + 1 => k

-- @entry equation-parts
def pred'' : Nat → Nat
  | 0 => 0
  | k + 1 => k

-- @entry inductive-parts
inductive Two where
  | one
  | two

-- @entry projection-parts
example (p q : Prop) (h : p ∧ q) : p := h.1

-- @entry from-in-show-from
example (p : Prop) (hp : p) : p := show p from hp

-- @entry match-discriminant
example (n : Nat) : Nat := match n with
  | _ => 0

-- @entry have-let-suffices-parts
example (p : Prop) (hp : p) : p := have h : p := hp; h
example (p : Prop) (hp : p) : p := have : p := hp; this
example (p : Prop) (hp : p) : p := suffices h : p from h; hp

end Structural
