-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.ZMod.Defs

/-!
# NotAGroupTable
Lesson 36-00 (read only): multiplication of remainders modulo 4, on the four values 0, 1, 2, 3.
The first claim says `1` is an identity for it. The second says every value has an inverse.
Lean checks each claim on every case with `decide`. Which claim does it accept?
-/
namespace NotAGroupTable

theorem one_is_identity : ∀ a : ZMod 4, 1 * a = a ∧ a * 1 = a := by
  decide

theorem every_value_has_inverse : ∀ a : ZMod 4, ∃ b : ZMod 4, b * a = 1 := by
  decide

end NotAGroupTable
