-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs
import Mathlib.Tactic.Group

/-!
# GroupIgnoresCommutativity
Lesson 36-02: which identities does `group` prove? It closes `a * b * c * (b * c)⁻¹ = a` in any
group. Then it is asked for `a * b = b * a`, first in an arbitrary group and then in a
commutative group, where the identity is true. Read both messages.
-/
namespace GroupIgnoresCommutativity

theorem cancel_pair {G : Type} [Group G] (a b c : G) : a * b * c * (b * c)⁻¹ = a := by
  group

/--
error: `group` made no progress
G : Type
inst✝ : Group G
a b : G
⊢ a * b = b * a
-/
#guard_msgs in
example {G : Type} [Group G] (a b : G) : a * b = b * a := by
  group

/--
error: `group` made no progress
G : Type
inst✝ : CommGroup G
a b : G
⊢ a * b = b * a
-/
#guard_msgs in
example {G : Type} [CommGroup G] (a b : G) : a * b = b * a := by
  group

end GroupIgnoresCommutativity
