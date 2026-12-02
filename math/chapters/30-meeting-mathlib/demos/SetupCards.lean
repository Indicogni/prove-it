-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# SetupCards
Lesson 30-01: the Mathlib names the lesson and its exercises use, each with its type as Lean
prints it on this pin. Read each one before you use it: what does it take, and what does it give?
-/
namespace SetupCards

/--
info: lt_add_one.{u_1} {α : Type u_1} [One α] [AddZeroClass α] [PartialOrder α] [ZeroLEOneClass α] [NeZero 1]
  [AddLeftStrictMono α] (a : α) : a < a + 1
-/
#guard_msgs (whitespace := lax) in
#check lt_add_one

/--
info: half_pos.{u_1} {α : Type u_1} [Semifield α] [PartialOrder α] [PosMulReflectLT α] {a : α} [IsStrictOrderedRing α]
  (h : 0 < a) : 0 < a / 2
-/
#guard_msgs (whitespace := lax) in
#check half_pos

/--
info: half_lt_self.{u_1} {α : Type u_1} [Semifield α] [PartialOrder α] [PosMulReflectLT α] {a : α} [IsStrictOrderedRing α] :
  0 < a → a / 2 < a
-/
#guard_msgs (whitespace := lax) in
#check half_lt_self

/-- info: not_lt.{u_1} {α : Type u_1} [LinearOrder α] {a b : α} : ¬a < b ↔ b ≤ a -/
#guard_msgs in
#check not_lt

end SetupCards
