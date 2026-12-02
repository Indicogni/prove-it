-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs
import Mathlib.Data.ZMod.Defs

/-!
# SquaresToOne
Warm-up for lesson 36-05: a two-node blueprint. In a group where every element squares to `1`,
each element is its own inverse, and any two elements commute. Both statements are written. The
second sentence of the paper proof uses the first: which one do you prove first, and how does the
second cite it?
-/
namespace SquaresToOne

/-- Node 1: if every element squares to `1`, every element is its own inverse. -/
theorem inv_self {G : Type} [Group G] (h : ∀ g : G, g * g = 1) (g : G) : g⁻¹ = g := by
  -- >>> GAP g1 (warm-up): g times g is 1, so g undoes g; find the library fact that says so.
  exact inv_eq_of_mul_eq_one_right (h g)
  -- <<< GAP g1

/-- Node 2, which uses node 1: if every element squares to `1`, the group is commutative. -/
theorem comm_of_sq {G : Type} [Group G] (h : ∀ g : G, g * g = 1) (a b : G) :
    a * b = b * a := by
  -- >>> GAP g2 (warm-up): turn a * b into its own inverse, expand the inverse, then use node 1.
  rw [← inv_self h (a * b), mul_inv_rev, inv_self h a, inv_self h b]
  -- <<< GAP g2

/-- The remainders modulo 2 under addition, renamed as a group written with `*`: the two elements
are `ofAdd 0` (the identity) and `ofAdd 1`, and `ofAdd 1 * ofAdd 1 = ofAdd 0`. In this group every
element squares to `1`. -/
theorem sq_two : ∀ g : Multiplicative (ZMod 2), g * g = 1 := by
  intro g
  exact (by decide : ∀ x : ZMod 2, x + x = 0) g

/-- `inv_self` applied to that group: its hypothesis can hold. -/
theorem inv_self_witness :
    (Multiplicative.ofAdd (1 : ZMod 2))⁻¹ = Multiplicative.ofAdd 1 :=
  inv_self sq_two _

/-- `comm_of_sq` applied to that group. -/
theorem comm_of_sq_witness (a b : Multiplicative (ZMod 2)) : a * b = b * a :=
  comm_of_sq sq_two a b

end SquaresToOne
