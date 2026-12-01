-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# BudgetFacts
Warm-up for lesson 09-04. The Collatz count with a budget of steps (`collatzFuel`), the rules
`Reaches` for a real step count, and the soundness proof that ties them, with its first case
left for you. Then three facts about the walk from 12: one budget that is enough, one that is
one step too small, and the step count you may trust. Nothing here says that every walk ends.
-/
namespace BudgetFacts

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

/-- `Reaches n k`: the Collatz walk from `n` gets to a number at most 1 in exactly `k` steps. -/
inductive Reaches : Nat → Nat → Prop
  | stop (n : Nat) : n ≤ 1 → Reaches n 0
  | step (n k : Nat) : ¬n ≤ 1 → Reaches (collatzNext n) k → Reaches n (k + 1)

/-- Soundness: an answer `Outcome.done k` is a real step count. -/
theorem collatzFuel_sound (fuel n k : Nat) (h : collatzFuel fuel n = Outcome.done k) :
    Reaches n k := by
  induction fuel generalizing n k
  next => cases h
  next fuel ih =>
    rw [collatzFuel] at h
    split at h
    · -- the case `n ≤ 1`
      -- >>> GAP g1 (warm-up): read what `h` says about `k`, then use the rule `stop`.
      cases h
      exact Reaches.stop n (by assumption)
      -- <<< GAP g1
    · split at h
      · cases h
        exact Reaches.step n _ (by assumption) (ih _ _ (by assumption))
      · cases h

/-- With a budget of 10, the count from 12 answers. -/
theorem twelve_in_ten : collatzFuel 10 12 = Outcome.done 9 := by
  -- >>> GAP g2 (warm-up): let Lean run the count on these fixed inputs.
  decide
  -- <<< GAP g2

/-- With a budget of 9, it runs out. -/
theorem twelve_in_nine : collatzFuel 9 12 = Outcome.outOfFuel := by
  -- >>> GAP g3 (warm-up): the same move as g2.
  decide
  -- <<< GAP g3

/-- The step count from 12 that you may trust. -/
theorem reaches_twelve : Reaches 12 9 := by
  -- >>> GAP g4 (warm-up): one application of `collatzFuel_sound`; which budget works?
  exact collatzFuel_sound 10 12 9 twelve_in_ten
  -- <<< GAP g4

/-- Witness: `collatzFuel_sound` applied to one real run, the walk from 6 with a budget of 10. -/
theorem collatzFuel_sound_witness : Reaches 6 8 := collatzFuel_sound 10 6 8 (by decide)

end BudgetFacts
