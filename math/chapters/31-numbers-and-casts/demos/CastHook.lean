-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Int.Notation
import Mathlib.Tactic.NormNum

/-!
# CastHook
The chapter 31 hook, also in lesson 31-01: two expressions that both read "2 minus 3, as an
integer". Are they equal? Where does the cast sit in each?
-/
namespace CastHook

example : ((2 - 3 : ℕ) : ℤ) ≠ (2 : ℤ) - 3 := by decide

/-- info: 0 -/
#guard_msgs in
#eval ((2 - 3 : ℕ) : ℤ)

/-- info: -1 -/
#guard_msgs in
#eval (2 : ℤ) - 3

/-- info: ↑((2 : ℕ) - (3 : ℕ)) : ℤ -/
#guard_msgs in
set_option pp.numericTypes true in
#check ((2 - 3 : ℕ) : ℤ)

/-- info: (2 : ℤ) - (3 : ℤ) : ℤ -/
#guard_msgs in
set_option pp.numericTypes true in
#check (2 : ℤ) - 3

end CastHook
