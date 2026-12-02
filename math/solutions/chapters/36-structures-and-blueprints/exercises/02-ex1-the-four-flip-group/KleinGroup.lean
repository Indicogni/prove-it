-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Algebra.Group.Defs
import Mathlib.Tactic.Group
import Mathlib.Tactic.NoncommRing

/-!
# KleinGroup
Warm-up for lesson 36-02. Four of the square's symmetries, `r0`, `r2` and the two flips across
the axes, make a group of their own: the Klein four-group. Prove its four laws, watch them become
a Mathlib `Group`, then let Mathlib's `group` tactic do a proof it was written for. Which of your
lines does the instance save you from writing again? Last, the same split for rings: an identity of
every ring, where `a * b` and `b * a` may differ.
-/
namespace KleinGroup

/-- The Klein four-group, as four moves of the square: `e` does nothing, `h` flips across the
horizontal axis, `v` across the vertical axis, and `r` is the half turn. -/
inductive Klein where
  | e | h | v | r
  deriving DecidableEq

namespace Klein

/-- Do `b`, then `a`. Each move undone by itself; any two different flips or turns give the
third one. The first row says that `e` changes nothing. -/
def mul : Klein → Klein → Klein
  | e, x => x
  | h, e => h
  | h, h => e
  | h, v => r
  | h, r => v
  | v, e => v
  | v, h => r
  | v, v => e
  | v, r => h
  | r, e => r
  | r, h => v
  | r, v => h
  | r, r => e

/-- Every move undoes itself, so the inverse of `a` is `a`. -/
def inv (a : Klein) : Klein := a

end Klein

/-- Associativity of `Klein.mul`. -/
theorem klein_mul_assoc (a b c : Klein) :
    Klein.mul (Klein.mul a b) c = Klein.mul a (Klein.mul b c) := by
  -- >>> GAP g1 (warm-up): check every triple of moves.
  cases a <;> cases b <;> cases c <;> rfl
  -- <<< GAP g1

/-- `e` first changes nothing. -/
theorem klein_one_mul (a : Klein) : Klein.mul Klein.e a = a := by
  -- >>> GAP g2 (warm-up): check every move.
  cases a <;> rfl
  -- <<< GAP g2

/-- `e` second changes nothing. -/
theorem klein_mul_one (a : Klein) : Klein.mul a Klein.e = a := by
  -- >>> GAP g3 (warm-up): check every move.
  cases a <;> rfl
  -- <<< GAP g3

/-- The inverse, done after the move, gives `e`. -/
theorem klein_inv_mul_cancel (a : Klein) : Klein.mul (Klein.inv a) a = Klein.e := by
  -- >>> GAP g4 (warm-up): check every move.
  cases a <;> rfl
  -- <<< GAP g4

/-- `Klein` as a group in Mathlib's sense, built from the four laws above. -/
instance : Group Klein where
  mul := Klein.mul
  one := Klein.e
  inv := Klein.inv
  mul_assoc := klein_mul_assoc
  one_mul := klein_one_mul
  mul_one := klein_mul_one
  inv_mul_cancel := klein_inv_mul_cancel

/-- Every move, done twice, is the identity. -/
theorem klein_sq (a : Klein) : a * a = 1 := by
  -- >>> GAP g5 (warm-up): check every move.
  cases a <;> rfl
  -- <<< GAP g5

/-- `b` next to its inverse cancels, and `a` is left. The proof must use `group`. -/
theorem klein_identity (a b : Klein) : a * b * b⁻¹ = a := by
  -- >>> GAP g6 (warm-up): an identity of every group.
  group
  -- <<< GAP g6

/-- In every ring, `(a + b) * (a - b)` expands with both middle terms kept: `a * b` and `b * a`
need not cancel. The proof must use `noncomm_ring`. -/
theorem square_diff {R : Type} [Ring R] (a b : R) :
    (a + b) * (a - b) = a * a - a * b + b * a - b * b := by
  -- >>> GAP g7 (warm-up): an identity of every ring.
  noncomm_ring
  -- <<< GAP g7

end KleinGroup
