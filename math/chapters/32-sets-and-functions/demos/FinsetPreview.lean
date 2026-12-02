-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- @readonly
import Mathlib.Data.Finset.Card
/-!
# FinsetPreview
Lesson 32-05, for a `:::preview` fold only (chapter 34 introduces `Finset`): the same list of
numbers as a `Finset`, Mathlib's type of finite sets stored as data. Read-only, because `Finset` is
not part of the course's constructs before lesson 34-01. Count the elements and compare with
`SetCannotCount`.
-/
namespace FinsetPreview

/-- info: 3 -/
#guard_msgs in
#eval ({3, 1, 2, 1} : Finset ℕ).card

/-- info: true -/
#guard_msgs in
#eval (2 : ℕ) ∈ ({1, 2, 3} : Finset ℕ)

/-- The count, proved by evaluation in the kernel. -/
theorem card_three : ({3, 1, 2, 1} : Finset ℕ).card = 3 := by
  decide

/-- info: ↑{1, 2, 3} : Set ℕ -/
#guard_msgs in
#check (({1, 2, 3} : Finset ℕ) : Set ℕ)

/-- info: Set.Finite.{u} {α : Type u} (s : Set α) : Prop -/
#guard_msgs in
#check Set.Finite

end FinsetPreview
