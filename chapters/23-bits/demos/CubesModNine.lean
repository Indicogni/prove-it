-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Std.Tactic.BVDecide
/-!
# CubesModNine
Lesson 23-02, math lens: every cube of a natural number leaves remainder 0, 1 or 8 when divided
by 9. Does the same hold for cubes of 64-bit words, where multiplication wraps? `bv_decide`
searches every word. Read its answer: which `x` does it report?
-/
namespace CubesModNine

/--
error: The prover found a counterexample, consider the following assignment:
x = 18446744073709551615
-/
#guard_msgs in
theorem cube_mod_nine_word (x : UInt64) :
    x * x * x % 9 = 0 ∨ x * x * x % 9 = 1 ∨ x * x * x % 9 = 8 := by
  bv_decide

end CubesModNine
