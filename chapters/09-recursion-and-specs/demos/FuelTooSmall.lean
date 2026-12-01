-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FuelTooSmall
The last line of `examples/FuelSound.lean` asks `decide` to check one run of the budgeted Collatz
count, `collatzFuel 10 6 = Outcome.done 8`. What does `decide` say when the budget is `5`?
-/
namespace FuelTooSmall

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

/--
error: Tactic `decide` proved that the proposition
  collatzFuel 5 6 = Outcome.done 8
is false
-/
#guard_msgs in
example : collatzFuel 5 6 = Outcome.done 8 := by decide

end FuelTooSmall
