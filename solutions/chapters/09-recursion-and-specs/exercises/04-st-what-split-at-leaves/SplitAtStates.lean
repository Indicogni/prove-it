-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SplitAtStates
Read-the-state item 09-04-st. The Collatz count with a budget again. `collatzFuel_done_lt` is
proved, with an anchor on every step: an answer `Outcome.done k` always comes with fewer than
`fuel` steps. Read the state at the anchors, answer the questions in `ANSWERS.toml`, then prove
`collatzFuel_done_zero`. Nothing here says which budget is enough for a given start.
-/
namespace SplitAtStates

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

/-- An answer `Outcome.done k` uses fewer than `fuel` steps. What does each `split at h` leave? -/
theorem collatzFuel_done_lt (fuel n k : Nat) (h : collatzFuel fuel n = Outcome.done k) :
    k < fuel := by
  induction fuel generalizing n k -- @at r1
  next => cases h -- @at r2
  next fuel ih =>
    rw [collatzFuel] at h -- @at r3
    split at h -- @at r4
    · cases h -- @at r5
      omega -- @at r6
    · split at h -- @at r7
      · cases h -- @at r8
        have hk := ih _ _ (by assumption) -- @at r9
        omega -- @at r10
      · cases h -- @at r11

/-- Your theorem: when the count answers `Outcome.done 0`, the start was already at most 1. -/
theorem collatzFuel_done_zero (fuel n : Nat) (h : collatzFuel fuel n = Outcome.done 0) :
    n ≤ 1 := by
  -- >>> GAP g1 (read-state): split the fuel into its two shapes, then split `h` as the model does.
  cases fuel
  next => cases h
  next fuel =>
    rw [collatzFuel] at h
    split at h
    · assumption
    · split at h
      · cases h
      · cases h
  -- <<< GAP g1

/-- Witness: `collatzFuel_done_zero` applied to one real run, from 1 with a budget of 3. -/
theorem collatzFuel_done_zero_witness : 1 ≤ 1 := collatzFuel_done_zero 3 1 (by decide)

end SplitAtStates
