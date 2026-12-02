-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Subgroup.Defs
import Mathlib.Algebra.Group.Units.Defs

/-!
# SubgroupFields
Lesson 36-04: what are a `Subgroup` and a unit in Mathlib? `#print` lists the fields of each.
Which of them are data, and which are proofs? Where have you seen that pattern before in this
chapter?
-/
namespace SubgroupFields

/--
info: structure Subgroup.{u_3} (G : Type u_3) [Group G] : Type u_3
number of parameters: 2
parents:
  Subgroup.toSubmonoid : Submonoid G
fields:
  Subsemigroup.carrier : Set G
  Subsemigroup.mul_mem' : ∀ {a b : G}, a ∈ self.carrier → b ∈ self.carrier → a * b ∈ self.carrier
  Submonoid.one_mem' : 1 ∈ self.carrier
  Subgroup.inv_mem' : ∀ {x : G}, x ∈ self.carrier → x⁻¹ ∈ self.carrier
constructor:
  Subgroup.mk.{u_3} {G : Type u_3} [Group G] (toSubmonoid : Submonoid G)
    (inv_mem' : ∀ {x : G}, x ∈ toSubmonoid.carrier → x⁻¹ ∈ toSubmonoid.carrier) : Subgroup G
field notation resolution order:
  Subgroup, Submonoid, Subsemigroup
-/
#guard_msgs (whitespace := lax) in
#print Subgroup

/--
info: structure Units.{u} (α : Type u) [Monoid α] : Type u
number of parameters: 2
fields:
  Units.val : α
  Units.inv : α
  Units.val_inv : ↑self * self.inv = 1
  Units.inv_val : self.inv * ↑self = 1
constructor:
  Units.mk.{u} {α : Type u} [Monoid α] (val inv : α) (val_inv : val * inv = 1) (inv_val : inv * val = 1) : αˣ
-/
#guard_msgs (whitespace := lax) in
#print Units

end SubgroupFields
