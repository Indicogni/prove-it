-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# HalveSound
Core exercise for lesson 09-04 (math). The Collatz count with a budget and its soundness proof,
complete, as a model. Below it, a new walk: halve until you reach a number below 2, again with a
budget, and new rules `HalvesTo` for a real count of halvings. Its rules state their side
conditions with `<` and `2 ≤` instead of `≤ 1`. Prove the new soundness theorem by changing the
model where it has to change. Neither theorem says how many halvings a number needs.
-/
namespace HalveSound

/-- One Collatz step: halve an even number, send an odd `n` to `3 * n + 1`. -/
def collatzNext (n : Nat) : Nat :=
  if n % 2 = 0 then n / 2 else 3 * n + 1

/-- What a fuel-bounded count can report: an answer, or that the budget ran out. -/
inductive Outcome where
  | done (steps : Nat)
  | outOfFuel
  deriving Repr, DecidableEq

/-- The Collatz step count from `n` within `fuel` steps. -/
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

/-- The model: an answer `Outcome.done k` of the Collatz count is a real step count. -/
theorem collatzFuel_sound (fuel n k : Nat) (h : collatzFuel fuel n = Outcome.done k) :
    Reaches n k := by
  induction fuel generalizing n k
  next => cases h
  next fuel ih =>
    rw [collatzFuel] at h
    split at h
    · cases h
      exact Reaches.stop n (by assumption)
    · split at h
      · cases h
        exact Reaches.step n _ (by assumption) (ih _ _ (by assumption))
      · cases h

/-- The number of halvings from `n` to a number below 2, within `fuel` steps. -/
def halveFuel : Nat → Nat → Outcome
  | 0, _ => Outcome.outOfFuel
  | fuel + 1, n =>
    if n ≤ 1 then Outcome.done 0
    else match halveFuel fuel (n / 2) with
      | Outcome.done k => Outcome.done (k + 1)
      | Outcome.outOfFuel => Outcome.outOfFuel

/-- `HalvesTo n k`: halving `n` again and again reaches a number below 2 after exactly `k`
halvings. -/
inductive HalvesTo : Nat → Nat → Prop
  | stop (n : Nat) : n < 2 → HalvesTo n 0
  | step (n k : Nat) : 2 ≤ n → HalvesTo (n / 2) k → HalvesTo n (k + 1)

/-- Your theorem: an answer `Outcome.done k` of the halving count is a real count of halvings. -/
theorem halveFuel_sound (fuel n k : Nat) (h : halveFuel fuel n = Outcome.done k) :
    HalvesTo n k := by
  -- >>> GAP g1 (core): copy the model's shape; the rules now ask for `n < 2` and `2 ≤ n`.
  induction fuel generalizing n k
  next => cases h
  next fuel ih =>
    rw [halveFuel] at h
    split at h
    · cases h
      exact HalvesTo.stop n (by omega)
    · split at h
      · cases h
        exact HalvesTo.step n _ (by omega) (ih _ _ (by assumption))
      · cases h
  -- <<< GAP g1

/-- Witness: `halveFuel_sound` applied to one real run, the halvings from 12 with a budget of 10. -/
theorem halveFuel_sound_witness : HalvesTo 12 3 := halveFuel_sound 10 12 3 (by decide)

end HalveSound
