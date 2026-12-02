-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
/-!
# SeniorAccounts
Lesson 32-01, code lens: account records and two sets of them, the seniors and the adults. Is every
senior an adult, and what does the proof state hold after the first move? The records model an id
and an age only, not how either was checked.
-/
namespace SeniorAccounts

/-- An account record: a numeric id and an age in years. -/
structure Account where
  id : ℕ
  age : ℕ

/-- The seniors (65 or older) inside the adults (18 or older). What does `ha` say after the first
line? -/
theorem seniors_sub_adults : {a : Account | 65 ≤ a.age} ⊆ {a | 18 ≤ a.age} := by
  intro a ha -- @at a1 -- @safe
  have h : 65 ≤ a.age := ha -- @at a2
  change 18 ≤ a.age -- @at a3
  omega -- @at a4

end SeniorAccounts
