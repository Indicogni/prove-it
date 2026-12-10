-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StaleReply
An assistant's reply for exercise 45-01-ex2: two facts about the scoreboard, each with a one-line
proof that names a library lemma. The reply says both proofs were checked.
-/
namespace StaleReply

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/-- A board with at least one score has a positive length. -/
theorem board_length_pos (xs : List Nat) (h : xs ≠ []) : 0 < xs.length := by
  exact List.length_pos_of_ne_nil h

/-- A board of length zero has top score zero. -/
theorem best_of_length_zero (xs : List Nat) (h : xs.length = 0) : best xs = 0 := by
  simp only [List.length_eq_zero.mp h, best]

end StaleReply
