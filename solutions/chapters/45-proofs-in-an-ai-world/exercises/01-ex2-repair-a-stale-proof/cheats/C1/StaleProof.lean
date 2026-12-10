-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# StaleProof
Core (code) for lesson 45-01. An assistant proved these two facts about the scoreboard; its reply
is `audit/StaleReply.lean`, and its proofs name library lemmas this pin does not know. Prove both
facts here, on this pin.
-/
namespace StaleProof

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 0
  | x :: xs => if best xs ≤ x then x else best xs

/-- A board with at least one score has a positive length. -/
theorem board_length_pos (xs : List Nat) (h : xs ≠ []) : 0 < xs.length := by
  -- >>> GAP g1 (core): the assistant's proof, repaired on this pin.
  cases xs with
  | nil => exact absurd rfl h
  | cons x xs => simp
  -- <<< GAP g1

/-- A board of length zero has top score zero. -/
theorem best_of_length_zero (xs : List Nat) (h : xs.length = 0) : best xs = 0 := by
  -- >>> GAP g2 (core): the assistant's proof, repaired on this pin.
  cases xs with
  | nil => rfl
  | cons x xs => simp at h
  -- <<< GAP g2

/-- Witness: `board_length_pos` on the board `[7]`, which is not empty. -/
theorem board_length_pos_witness : 0 < [7].length :=
  board_length_pos [7] (List.cons_ne_nil 7 [])

/-- Witness: `best_of_length_zero` on the empty board, whose length is zero. -/
theorem best_of_length_zero_witness : best [] = 0 :=
  best_of_length_zero [] rfl

end StaleProof
