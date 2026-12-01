-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CalcChainTree
The chain from `a + b + c` to `c + b + a` with every link in place, as one proof. Lesson 07-05
draws it as a tree of goals, beside the chain that stops one link short (`demos/CalcEveryLink.lean`).
What is left of the goal after each of the two `calc` blocks?
-/
namespace CalcChainTree

theorem full_chain (a b c : Nat) : a + b + c = c + b + a := by
  calc a + b + c = c + (a + b) := by rw [Nat.add_comm] -- @at k0 -- @choice
    _ = c + (b + a) := by rw [Nat.add_comm a b]
    _ = c + b + a := by rw [Nat.add_assoc]

end CalcChainTree
