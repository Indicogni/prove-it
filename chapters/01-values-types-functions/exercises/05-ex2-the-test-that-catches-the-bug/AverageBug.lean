-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AverageBug
Core (code) for lesson 01-05: a teammate's `averageBuggy` forgot the parentheses. Find a test that
passes although the bug is there, a test that catches it, and write down, as a theorem, what the
buggy function really returns at one input. You write numbers and one proof step.
-/
namespace AverageBug

/-- Meant: the average of a and b, rounded down. -/
def averageBuggy (a b : Nat) : Nat := a + b / 2

/-- The average of two natural numbers, rounded down. -/
def average (a b : Nat) : Nat := (a + b) / 2

/-- First input of a test that passes: at `passA` and `passB` the two functions agree. Not 0. -/
def passA : Nat :=
  -- >>> GAP g1 (core): a natural number other than 0, the first input of a passing test
  sorry -- GAP
  -- <<< GAP g1

/-- Second input of the passing test. -/
def passB : Nat :=
  -- >>> GAP g2 (core): a natural number, the second input of the passing test
  sorry -- GAP
  -- <<< GAP g2

/-- First input of a test that catches the bug: at `failA` and `failB` the two functions differ. -/
def failA : Nat :=
  -- >>> GAP g3 (core): a natural number, the first input of a failing test
  sorry -- GAP
  -- <<< GAP g3

/-- Second input of the failing test. -/
def failB : Nat :=
  -- >>> GAP g4 (core): a natural number, the second input of the failing test
  sorry -- GAP
  -- <<< GAP g4

/-- A test that records what `averageBuggy` really returns at 4 and 7. -/
theorem buggy_4_7 : averageBuggy 4 7 = 7 := by
  -- >>> GAP g5 (core): one step that proves this equation
  sorry -- GAP
  -- <<< GAP g5

end AverageBug
