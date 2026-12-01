-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FuelSound
The Collatz count with a budget of steps, called fuel, and a relation `Reaches n k` that says by
two rules what a step count is. `collatzFuel_sound` ties the two together. When the budgeted
count answers `Outcome.done k`, is `k` a real step count? And what does the theorem say about an
answer of `Outcome.outOfFuel`? Nothing here says that the walk from every start reaches 1.
-/
namespace FuelSound

/-- One Collatz step: halve an even number, send an odd `n` to `3 * n + 1`. -/
def collatzNext (n : Nat) : Nat :=
  if n % 2 = 0 then n / 2 else 3 * n + 1

/-- What a fuel-bounded count can report: an answer, or that the budget ran out. -/
inductive Outcome where
  | done (steps : Nat)
  | outOfFuel
  deriving Repr, DecidableEq

/-- The step count from `n` to 1 within `fuel` steps, saying when the budget ran out. -/
def collatzFuel : Nat → Nat → Outcome
  | 0, _ => Outcome.outOfFuel
  | fuel + 1, n =>
    if n ≤ 1 then Outcome.done 0
    else match collatzFuel fuel (collatzNext n) with
      | Outcome.done k => Outcome.done (k + 1)
      | Outcome.outOfFuel => Outcome.outOfFuel

#eval collatzFuel 10 6 -- @at run10

#eval collatzFuel 5 6 -- @at run5

/-- `Reaches n k`: the Collatz walk from `n` gets to a number at most 1 in exactly `k` steps.
Two rules build every proof of it: stop where you are, or take one step and keep going. -/
inductive Reaches : Nat → Nat → Prop
  | stop (n : Nat) : n ≤ 1 → Reaches n 0
  | step (n k : Nat) : ¬n ≤ 1 → Reaches (collatzNext n) k → Reaches n (k + 1)

/-- Soundness: an answer `Outcome.done k` is a real step count. The proof follows the fuel down.
After `split at h`, which cases are left, and which of them can still produce `Outcome.done k`? -/
theorem collatzFuel_sound (fuel n k : Nat) (h : collatzFuel fuel n = Outcome.done k) :
    Reaches n k := by
  induction fuel generalizing n k -- @at s1
  next => cases h -- @at s2
  next fuel ih =>
    rw [collatzFuel] at h -- @at s3
    split at h -- @at s4
    · cases h -- @at s5
      exact Reaches.stop n (by assumption) -- @at s6
    · split at h -- @at s7
      · cases h -- @at s8
        exact Reaches.step n _ (by assumption) (ih _ _ (by assumption)) -- @at s9
      · cases h -- @at s10

/-- A step count you can trust, from one run of the budgeted count. -/
example : Reaches 6 8 := collatzFuel_sound 10 6 8 (by decide)

/-- info: 'FuelSound.collatzFuel_sound' does not depend on any axioms -/
#guard_msgs in
#print axioms collatzFuel_sound

end FuelSound
