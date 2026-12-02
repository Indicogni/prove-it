-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib
/-!
# BytesHaveNoOrderedRing
Lesson 30-04, code lens: `UInt8` is a byte, the numbers 0 to 255, where arithmetic wraps around
past 255 as it does in most programming languages. The same lemma, the same statement, on bytes.
Does Lean accept it?
-/
namespace BytesHaveNoOrderedRing

theorem two_mul_le_bytes (a b : UInt8) : 2 * a * b ≤ a ^ 2 + b ^ 2 :=
  two_mul_le_add_sq a b

end BytesHaveNoOrderedRing
