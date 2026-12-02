-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.GroupTheory.Coset.Card
import Mathlib.Algebra.Group.Subgroup.ZPowers.Basic
import Mathlib.Algebra.Group.Subgroup.Finite
import Mathlib.Data.Nat.Prime.Defs

/-!
# NoShortcut
Lesson 36-05: these are the imports of the chapter's blueprint exercises. Mathlib proves "a group
of prime order is cyclic" as `isCyclic_of_prime_card`. A teammate cites it to finish in one line.
What does Lean say under these imports?
-/
namespace NoShortcut

theorem cyclic_of_prime {G : Type} [Group G] {p : ℕ} [Fact p.Prime] (h : Nat.card G = p) :
    IsCyclic G :=
  isCyclic_of_prime_card h

end NoShortcut
