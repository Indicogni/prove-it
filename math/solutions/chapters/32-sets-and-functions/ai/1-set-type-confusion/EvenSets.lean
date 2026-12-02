-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Algebra.Ring.Parity
import Mathlib.Tactic.Common
/-!
# EvenSets
AI item 32-ai1. The spec in prose: a set `S : Set ℕ` is *even-complete* when every even number
is in `S`. An assistant's definition is copied unchanged from `output/Contract.lean.txt`. You
write your own definition from the prose, prove the theorems that test it on four named sets and
two families of sets, and show where the assistant's definition and the prose disagree. The file
says nothing about which odd numbers an even-complete set contains.
-/
namespace EvenSets

/-- Every natural number. -/
def allNumbers : Set ℕ := Set.univ

/-- No number at all. -/
def noNumbers : Set ℕ := ∅

/-- The even numbers. -/
def evens : Set ℕ := {n | Even n}

/-- The odd numbers. -/
def odds : Set ℕ := {n | Odd n}

/-- The assistant's definition, copied unchanged from `output/Contract.lean.txt`, under another
name. Read the binder `x : S` before you read anything else. -/
def assistantEvenComplete (S : Set ℕ) : Prop := ∀ x : S, Even (x : ℕ)

/-- A set `S` of natural numbers is even-complete when every even number is in `S`. -/
-- >>> GAP s1 (ai): write the definition from the prose spec above.
def EvenComplete (S : Set ℕ) : Prop :=
  ∀ n, Even n → n ∈ S
-- <<< GAP s1

/-! ## Your definition, tested -/

/-- The set of all numbers is even-complete. -/
theorem holds_univ : EvenComplete allNumbers := by
  -- >>> GAP g1 (ai): every even number is in allNumbers.
  intro n _
  trivial
  -- <<< GAP g1

/-- The empty set is not. -/
theorem kills_empty : ¬ EvenComplete noNumbers := by
  -- >>> GAP g2 (ai): some even number is missing from noNumbers.
  intro h
  exact h 0 ⟨0, rfl⟩
  -- <<< GAP g2

/-- The even numbers are even-complete. -/
theorem holds_evens : EvenComplete evens := by
  -- >>> GAP g3 (ai): every even number is in evens.
  intro n hn
  exact hn
  -- <<< GAP g3

/-- The odd numbers are not. -/
theorem kills_odds : ¬ EvenComplete odds := by
  -- >>> GAP g4 (ai): some even number is not odd.
  intro h
  obtain ⟨m, hm⟩ := h 0 ⟨0, rfl⟩
  omega
  -- <<< GAP g4

/-- Leaving out one odd number keeps a set even-complete. -/
theorem holds_family (k : ℕ) : EvenComplete {n | n ≠ 2 * k + 1} := by
  -- >>> GAP g5 (ai): every even number differs from 2 * k + 1.
  intro n hn
  obtain ⟨r, rfl⟩ := hn
  change r + r ≠ 2 * k + 1
  omega
  -- <<< GAP g5

/-- Leaving out one even number does not. -/
theorem kills_family (k : ℕ) : ¬ EvenComplete {n | n ≠ 2 * k} := by
  -- >>> GAP g6 (ai): 2 * k is even and is left out.
  intro h
  exact h (2 * k) ⟨k, by omega⟩ rfl
  -- <<< GAP g6

/-! ## The evidence against the assistant's definition -/

/-- The assistant's definition holds for the empty set. -/
theorem assistant_empty : assistantEvenComplete noNumbers := by
  -- >>> GAP g7 (ai): show the assistant's definition holds for noNumbers.
  intro x
  exfalso
  exact x.2
  -- <<< GAP g7

/-- The assistant's definition fails for the set of all numbers. -/
theorem assistant_not_all : ¬ assistantEvenComplete allNumbers := by
  -- >>> GAP g8 (ai): show the assistant's definition fails for allNumbers.
  intro h
  obtain ⟨r, hr⟩ := h ⟨1, trivial⟩
  change 1 = r + r at hr
  omega
  -- <<< GAP g8

end EvenSets
