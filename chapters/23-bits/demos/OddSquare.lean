-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# OddSquare
Lesson 23-04, math lens: the square of an odd number leaves remainder 1 when divided by 8, for
every 64-bit word, where multiplication wraps. `bv_decide` settles the finite claim. What does it
say about natural numbers above `2 ^ 64`? (`demos/OddSquareNat.lean` asks `omega`.)
-/
namespace OddSquare

theorem odd_sq_word (x : UInt64) (h : x % 2 = 1) : x * x % 8 = 1 := by
  bv_decide

end OddSquare
