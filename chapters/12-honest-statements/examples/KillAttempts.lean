-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# KillAttempts
Read-the-state file for lesson 12-04. `dropsSmaller` is a wrong version of `orderedInsert`: one
branch lost an element. Two kill attempts try to show that a statement rejects it, at the same
input. One kill goes through; the other stops at a `sorry`. Read the hypothesis `h1` at each step:
what does each statement say at that input, and is it true there?
-/
namespace KillAttempts

/-- Insert `x` before the first element that is at least `x`. -/
def orderedInsert (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else y :: orderedInsert x ys

/-- A wrong version: in the second branch, `y` is not kept. -/
def dropsSmaller (x : Nat) : List Nat → List Nat
  | [] => [x]
  | y :: ys => if x ≤ y then x :: y :: ys else dropsSmaller x ys

/-- The result is one element longer than the list. -/
def oneLonger (f : Nat → List Nat → List Nat) : Prop :=
  ∀ p : Nat × List Nat, (f p.1 p.2).length = p.2.length + 1

/-- The inserted value occurs once more in the result than in the list. -/
def oneMoreX (f : Nat → List Nat → List Nat) : Prop :=
  ∀ p : Nat × List Nat, (f p.1 p.2).count p.1 = p.2.count p.1 + 1

theorem kill_by_length : ¬ oneLonger dropsSmaller := by
  intro h -- @at a1
  have h1 := h (2, [1, 3]) -- @at a2
  simp [dropsSmaller] at h1 -- @at a3

theorem kill_by_count : ¬ oneMoreX dropsSmaller := by
  intro h -- @at b1
  have h1 := h (2, [1, 3]) -- @at b2
  simp [dropsSmaller] at h1 -- @at b3
  sorry -- @at b4

end KillAttempts
