-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SimpCommOrdered
Lesson 10-01. `Nat.add_comm` says `a + b = b + a`: its two sides are the same terms in another
order. Every result of rewriting with it matches its left side again. Does `simp` loop when you
list it, or does it stop? Each proof below is checked.
-/
namespace SimpCommOrdered

theorem two_terms (a b : Nat) : a + b = b + a := by
  simp only [Nat.add_comm]

theorem three_terms (a b c : Nat) : a + b + c = c + b + a := by
  simp only [Nat.add_comm, Nat.add_left_comm]

theorem lengths_swapped (xs ys : List Nat) : (xs ++ ys).length = ys.length + xs.length := by
  simp [Nat.add_comm]

end SimpCommOrdered
