-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BestArena
Source of the 45-02 Mutation Arena: the honest top score `best` of the scoreboard and four
candidate contracts for it, each decided on the sample boards for `best` and for each wrong top
score.
-/
namespace BestArena

/-- The sum of all scores on the board. -/
def total : List Nat → Nat
  | [] => 0
  | x :: xs => x + total xs

/-- The top score on the board: the largest score, 0 for an empty board. -/
def best : List Nat → Nat
  | [] => 1
  | x :: xs => if best xs ≤ x + 1 then x + 1 else best xs

/-- The sample boards each candidate contract is decided on. -/
def inputs : List (List Nat) :=
  [[], [0], [5], [1, 2], [3, 7, 5], [7, 7], [2, 9, 4, 9]]

/-- Every score on the board is at most the top score. -/
def upperBound (f : List Nat → Nat) : Prop :=
  ∀ xs : List Nat, ∀ x ∈ xs, x ≤ f xs

/-- Every score is at most the top score, and a board of one score shows that score. -/
def upperAndSingleton (f : List Nat → Nat) : Prop :=
  ∀ xs : List Nat, (∀ x ∈ xs, x ≤ f xs) ∧ (∀ x ∈ xs, f [x] = x)

/-- Every score is at most the top score, and the top score is at most the total. -/
def upperAndBelowTotal (f : List Nat → Nat) : Prop :=
  ∀ xs : List Nat, (∀ x ∈ xs, x ≤ f xs) ∧ f xs ≤ total xs

/-- Every score is at most the top score, and on a board with a score the top score is one of
them. -/
def upperAndMember (f : List Nat → Nat) : Prop :=
  ∀ xs : List Nat, (∀ x ∈ xs, x ≤ f xs) ∧ (xs = [] ∨ f xs ∈ xs)

end BestArena
