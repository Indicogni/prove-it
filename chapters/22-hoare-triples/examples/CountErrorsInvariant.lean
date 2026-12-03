-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CountErrorsInvariant
Lesson 22-03's bridge back to chapter 20. The `for` loop `countErrors` of lesson 20-05, which
counts the server errors in a batch of responses, is a fold. A fold gets a loop rule with the
same three obligations as `loop_rule`: start, step and finish. Where, in the proof of that rule,
does the invariant travel from one pass to the next?
-/
namespace CountErrorsInvariant

/-- The number of codes in `codes` that are server errors, counted by a loop (lesson 20-05). -/
def countErrors (codes : Array Nat) : Nat := Id.run do
  let mut n := 0
  for c in codes do
    if c ≥ 500 then n := n + 1
  return n

/-- The specification (lesson 20-05): no errors in an empty list; otherwise look at the first
code, then count the rest. -/
def errorsIn : List Nat → Nat
  | [] => 0
  | c :: cs => if c ≥ 500 then errorsIn cs + 1 else errorsIn cs

/-- Step 1 of lesson 20-05: the loop is a left fold over the array's list, with the same step. -/
theorem countErrors_eq_foldl (codes : Array Nat) :
    countErrors codes = codes.toList.foldl (fun n c => if c ≥ 500 then n + 1 else n) 0 := by
  simp [countErrors, ← apply_ite]

/-- The loop rule for a fold. `inv rest n` is the invariant: with the codes `rest` still to read,
the state so far is `n`. -/
theorem fold_rule (f : Nat → Nat → Nat) (inv : List Nat → Nat → Prop) (Q : Nat → Prop)
    (xs : List Nat) (init : Nat)
    (start : inv xs init)
    (step : ∀ c rest n, inv (c :: rest) n → inv rest (f n c))
    (finish : ∀ n, inv [] n → Q n) :
    Q (xs.foldl f init) := by
  induction xs generalizing init with
  | nil =>
    exact finish init start -- @at f1
  | cons c rest ih =>
    exact ih (f init c) (step c rest init start) -- @at f2

/-- The loop counts what the specification counts. The invariant: the count so far, plus the
errors in the codes still to read, is the total. -/
theorem countErrors_correct (codes : Array Nat) :
    countErrors codes = errorsIn codes.toList := by
  rw [countErrors_eq_foldl] -- @at e0
  apply fold_rule _ (fun rest n => n + errorsIn rest = errorsIn codes.toList) -- @at e1
    (fun n => n = errorsIn codes.toList)
  · show 0 + errorsIn codes.toList = errorsIn codes.toList -- @at e2
    omega
  · intro c rest n hinv -- @at e3
    simp only [errorsIn] at hinv -- @at e4
    split <;> split at hinv <;> omega
  · intro n hinv -- @at e5
    simp only [errorsIn] at hinv -- @at e6
    omega

end CountErrorsInvariant
