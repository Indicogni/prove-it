-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FuelBlind
Two ways to give the Collatz count a budget of steps, called fuel. The first returns `none` when
it cannot answer; the second says which kind of "no answer" it is. With a budget of 100 steps,
what does each one say about 27? And with 200?
-/
namespace FuelBlind

/-- One Collatz step: halve an even number, send an odd `n` to `3 * n + 1`. -/
def collatzNext (n : Nat) : Nat :=
  if n % 2 = 0 then n / 2 else 3 * n + 1

/-- The step count from `n` to 1 within `fuel` steps; `none` otherwise. -/
def collatzFuelBlind : Nat → Nat → Option Nat
  | 0, _ => none
  | fuel + 1, n =>
    if n ≤ 1 then some 0
    else match collatzFuelBlind fuel (collatzNext n) with
      | some k => some (k + 1)
      | none => none

/-- info: none -/
#guard_msgs in
#eval collatzFuelBlind 100 27

/-- info: some 111 -/
#guard_msgs in
#eval collatzFuelBlind 200 27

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

/-- info: FuelBlind.Outcome.outOfFuel -/
#guard_msgs in
#eval collatzFuel 100 27

/-- info: FuelBlind.Outcome.done 111 -/
#guard_msgs in
#eval collatzFuel 200 27

-- A fuel function is structural, so `decide` evaluates it on fixed inputs.
example : collatzFuel 10 6 = Outcome.done 8 := by decide
example : collatzFuel 5 6 = Outcome.outOfFuel := by decide

end FuelBlind
