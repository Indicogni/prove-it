-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Order.Setoid.Basic
/-!
# SetoidKer
Lesson 32-05, for readers who know quotients from algebra: Mathlib's name for the relation "same
value under `f`", which the lesson builds by hand for `a / 60` and `a % n`. What does the library
call it, and which set holds the elements related to `b`?
-/
namespace SetoidKer

section
variable {α β : Type} (f : α → β) (a b : α)

/-- info: Setoid.ker f : Setoid α -/
#guard_msgs in
#check Setoid.ker f

/-- info: Setoid.ker_def : (Setoid.ker f) a b ↔ f a = f b -/
#guard_msgs in
#check (Setoid.ker_def : Setoid.ker f a b ↔ f a = f b)

/-- info: Setoid.ker_iff_mem_preimage : (Setoid.ker f) a b ↔ a ∈ f ⁻¹' {f b} -/
#guard_msgs in
#check (Setoid.ker_iff_mem_preimage : Setoid.ker f a b ↔ a ∈ f ⁻¹' {f b})

end

end SetoidKer
