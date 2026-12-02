-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# NatIsNat
Lesson 30-01: in a file that imports Mathlib, the number types have new names on screen. Is `ℕ`
a new type, or a new way to write an old one? Each `#check` below is pinned, so the page quotes
Lean's own answer.
-/
namespace NatIsNat

/-- info: ℕ : Type -/
#guard_msgs in
#check ℕ

/-- info: 3 : ℕ -/
#guard_msgs in
#check (3 : Nat)

-- Does `rfl` accept this equation?
example : ℕ = Nat := rfl

/-- info: Nat.lt_irrefl (n : ℕ) : ¬n < n -/
#guard_msgs in
#check Nat.lt_irrefl

/-- info: ℤ : Type -/
#guard_msgs in
#check ℤ

/-- info: ℚ : Type -/
#guard_msgs in
#check ℚ

/-- info: ℝ : Type -/
#guard_msgs in
#check ℝ

/-- info: 1 / 3 : ℚ -/
#guard_msgs in
#check (1 / 3 : ℚ)

end NatIsNat
