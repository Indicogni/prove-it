-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# IffNotSelf
Lesson 32-03: the clash at the heart of a diagonal argument has the form "`p` if and only if not
`p`". Refuted twice: once by splitting on whether `p` holds, once with no split. Which axioms does
each proof list?
-/
namespace IffNotSelf

/-- Refuted by a split on `p`. -/
theorem by_split (p : Prop) : ¬ (p ↔ ¬p) := by
  intro h
  by_cases hp : p
  · exact h.mp hp hp
  · exact hp (h.mpr hp)

/-- info: 'IffNotSelf.by_split' depends on axioms: [propext, Classical.choice, Quot.sound] -/
#guard_msgs in
#print axioms by_split

/-- Refuted with no split: first `¬p`, then `p` from it. -/
theorem no_split (p : Prop) : ¬ (p ↔ ¬p) := by
  intro h
  have hn : ¬p := fun hp => h.mp hp hp
  exact hn (h.mpr hn)

/-- info: 'IffNotSelf.no_split' does not depend on any axioms -/
#guard_msgs in
#print axioms no_split

end IffNotSelf
