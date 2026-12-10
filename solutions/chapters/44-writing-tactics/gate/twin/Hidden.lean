-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace AppendNorm.Hidden

-- @lesson 44-04
/-- Four atoms, grouped to the right on one side and to the left on the other. -/
theorem regroup (ws xs ys zs : List Nat) : ws ++ (xs ++ (ys ++ zs)) = ws ++ xs ++ ys ++ zs := by
  append_norm

-- @lesson 44-02
/-- Empty lists nested on both sides. -/
theorem nested_nil (xs : List Nat) : [] ++ ([] ++ xs ++ []) = (xs ++ []) ++ ([] ++ []) := by
  append_norm

-- @lesson 44-02
/-- Only empty lists. -/
theorem only_nil : ([] : List Nat) ++ [] = [] := by
  append_norm

-- @lesson 44-04
/-- Repeated atoms, regrouped. -/
theorem repeated (xs ys : List Nat) : xs ++ ys ++ (xs ++ ys) = xs ++ (ys ++ xs) ++ ys := by
  append_norm

-- @lesson 44-02
/-- Atoms that are applications: `xs.reverse` is one atom, `xs` another. -/
theorem reverse_atoms (xs ys : List Nat) :
    xs.reverse ++ (xs ++ ys.reverse) = xs.reverse ++ xs ++ ys.reverse := by
  append_norm

-- @lesson 44-02
/-- The same element in two one-element lists. -/
theorem repeated_single (a b : Nat) (xs : List Nat) :
    [a] ++ ([b] ++ xs) ++ [a] = [a] ++ [b] ++ (xs ++ [a]) := by
  append_norm

-- @lesson 44-02
/-- A one-element list whose element is an application. -/
theorem single_application (g : Nat → Nat) (n : Nat) (xs : List Nat) :
    [g n] ++ xs ++ [] = [] ++ [g n] ++ xs := by
  append_norm

-- @lesson 44-04
/-- Eight atoms, grouped differently. -/
theorem long_append (a b c d e f g h : List Nat) :
    a ++ b ++ c ++ d ++ e ++ f ++ g ++ h = a ++ (b ++ (c ++ (d ++ (e ++ (f ++ (g ++ h)))))) := by
  append_norm

-- @lesson 44-03
/-- The goal's variables were introduced by `intro`: they live in the goal's local context. -/
theorem after_intro : ∀ xs ys : List Nat, xs ++ [] ++ ys = xs ++ ([] ++ ys) := by
  intro xs ys
  append_norm

-- @lesson 44-03
/-- Two goals, each closed by its own call. -/
theorem two_goals (xs ys : List Nat) :
    xs ++ [] = [] ++ xs ∧ xs ++ (ys ++ xs) = xs ++ ys ++ xs :=
  ⟨by append_norm, by append_norm⟩

end AppendNorm.Hidden
