-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.LinearAlgebra.FiniteDimensional.Lemmas
import Mathlib.Tactic.Linter.Lint
/-!
# NullityApi
Gate 46: a small course library about the nullity of a linear map, the dimension of its kernel.
The draft called the definition `kerDim`; other files in the course's math package still use that
name. Before the file is proposed upstream, reviewers asked for four changes, listed in
`gate/README.md`. The file works over any division ring `K`, as Mathlib's linear algebra does: a
field is one.
-/
namespace NullityApi

open Module

variable {K V W : Type*} [DivisionRing K] [AddCommGroup V] [Module K V] [AddCommGroup W]
  [Module K W]

-- >>> GAP s1 (gate): the definition as the draft ships it. Add the docstring the reviewers asked for. -- @shipped
/-- The nullity of a linear map `f`: the dimension of its kernel. Like `Module.finrank`, it is
`0` when the kernel is not finite-dimensional. -/
noncomputable def nullity (f : V →ₗ[K] W) : ℕ :=
  finrank K (LinearMap.ker f)
-- <<< GAP s1

-- The draft's name for `nullity`. Files in the math package still use it.
-- >>> GAP s2 (gate): keep the old name working for those files: a docstring, then a dated deprecation. -- @shipped
/-- The nullity of a linear map under the draft's name, kept for files written before the rename.
Use `nullity`. -/
@[deprecated nullity (since := "2026-12-08")]
noncomputable def kerDim (f : V →ₗ[K] W) : ℕ :=
  nullity f
-- <<< GAP s2

-- >>> GAP helpers (gate): optional definitions and lemmas of your own, to the same standard.
/-- The nullity of a linear map is at most the dimension of its source. -/
theorem nullity_le_finrank [FiniteDimensional K V] [FiniteDimensional K W] (f : V →ₗ[K] W) :
    nullity f ≤ finrank K V :=
  Submodule.finrank_le (LinearMap.ker f)
-- <<< GAP helpers

/-- Rank–nullity, stated with `nullity`: the dimension of the range plus the nullity is the
dimension of the source. -/
theorem finrank_range_add_nullity [FiniteDimensional K V] (f : V →ₗ[K] W) :
    finrank K (LinearMap.range f) + nullity f = finrank K V := by
  -- >>> GAP g1 (gate): Mathlib's rank–nullity theorem, read through the definition of nullity.
  exact LinearMap.finrank_range_add_finrank_ker f
  -- <<< GAP g1


/-- A linear map from a finite-dimensional space has nullity zero exactly when it is
injective. -/
theorem nullity_eq_zero_iff [FiniteDimensional K V] (f : V →ₗ[K] W) :
    nullity f = 0 ↔ Function.Injective f := by
  -- >>> GAP g2 (gate): nullity zero means the kernel is the zero subspace.
  rw [nullity, Submodule.finrank_eq_zero, LinearMap.ker_eq_bot]
  -- <<< GAP g2

/-- A linear map into a space of smaller dimension has positive nullity: it sends some nonzero
vector to zero. -/
theorem nullity_pos_of_finrank_lt [FiniteDimensional K V] [FiniteDimensional K W]
    (f : V →ₗ[K] W) (h : finrank K W < finrank K V) : 0 < nullity f := by
  -- >>> GAP g3 (gate): count dimensions, with rank–nullity as a tool.
  have h1 := finrank_range_add_nullity f
  have h2 := Submodule.finrank_le (LinearMap.range f)
  omega
  -- <<< GAP g3

/-- The zero map sends everything to zero, so its nullity is the dimension of the source. -/
theorem nullity_zero : nullity (0 : V →ₗ[K] W) = finrank K V := by
  -- >>> GAP g4 (gate): the kernel of the zero map is the whole space.
  rw [nullity, LinearMap.ker_zero, finrank_top]
  -- <<< GAP g4

end NullityApi
