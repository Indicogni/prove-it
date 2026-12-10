-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Buckets
Gate 11, twin: a search midpoint, an ice bin and a token bucket, and three proofs that are
stuck. Each part below will not prove as it stands. For each part, ask the triage questions of
lesson 11-01 before you change anything, and record the kind you find in `ANSWERS.toml`.
-/
namespace Buckets

/-- The middle of the range from `lo` to `hi`, rounded down: where a binary search looks next. -/
def mid (lo hi : Nat) : Nat := (lo + hi) / 2

/-- The kilograms of ice in a bin that holds `cap` kilograms, after one more 3 kg load is
offered to a bin holding `level`: the load goes in when it fits, and is held back otherwise. -/
def addLoad (level cap : Nat) : Nat :=
  if level + 3 ≤ cap then level + 3 else level

/-- The level of an empty bin after `n` loads are offered, one at a time. -/
def loadsIn (cap : Nat) : Nat → Nat
  | 0 => 0
  | n + 1 => addLoad (loadsIn cap n) cap

/-- The free room in a bin that holds `cap` kilograms and has `level` in it. -/
def room (level cap : Nat) : Nat := cap - level

/-- The tokens left in a bucket that holds `remaining` tokens, after a request that costs `cost`
tokens: the request is approved when paying for it still leaves at least `reserve` tokens, and
refused otherwise; a refused request leaves the bucket as it was. The teammate's version:
`if reserve ≤ remaining - cost then remaining - cost else remaining`. -/
-- >>> GAP s1 (gate): write chargeWithReserve; start from the teammate's version
def chargeWithReserve (remaining cost reserve : Nat) : Nat :=
  if cost + reserve ≤ remaining then remaining - cost else remaining
-- <<< GAP s1

-- >>> GAP helpers (optional): your own lemmas
-- <<< GAP helpers

/-! ## Part 1: the teammate's claim about `mid` -/

/-- The teammate's claim: the midpoint is never below the start of the range. -/
theorem mid_claim : ∀ lo hi : Nat, lo ≤ mid lo hi := by
  -- >>> GAP g1 (gate): prove the claim, or prove mid_claim_neg instead; leave the other alone
  sorry -- GAP
  -- <<< GAP g1

/-- The claim's negation. -/
theorem mid_claim_neg : ¬ ∀ lo hi : Nat, lo ≤ mid lo hi := by
  -- >>> GAP g2 (gate): prove the negation, or prove mid_claim instead; leave the other alone
  intro h
  have hBad := h 2 0
  exact absurd hBad (by decide)
  -- <<< GAP g2

-- Write the body of the next definition as `∀ x : Nat × Nat, …`,
-- with `x.1` the start and `x.2` the end: the mutation check feeds it pairs.
-- >>> GAP s2 (gate): what a correct mid must satisfy, for any function f in its role
def midSpec (f : Nat → Nat → Nat) : Prop :=
  ∀ x : Nat × Nat, x.1 ≤ x.2 → x.1 ≤ f x.1 x.2 ∧ f x.1 x.2 ≤ x.2
-- <<< GAP s2

theorem midSpec_ref : midSpec mid := by
  -- >>> GAP g3 (gate): prove your statement for `mid`
  intro x hx
  unfold mid
  omega
  -- <<< GAP g3

/-! ## Part 2: the room left in the ice bin -/

/-- However many loads are offered to an empty bin, free room plus ice makes the capacity. -/
theorem loadsIn_room (cap n : Nat) : room (loadsIn cap n) cap + loadsIn cap n = cap := by
  -- >>> GAP g4 (gate): prove it for every capacity and every n
  have hle : loadsIn cap n ≤ cap := by
    induction n with
    | zero =>
      show 0 ≤ cap
      omega
    | succ k ih =>
      show addLoad (loadsIn cap k) cap ≤ cap
      by_cases hc : loadsIn cap k + 3 ≤ cap
      · rw [addLoad, ite_eq_left hc]
        omega
      · rw [addLoad, ite_eq_right hc]
        omega
  set_option maxHeartbeats 0 in
  unfold room
  omega
  -- <<< GAP g4

/-! ## Part 3: two promises about `chargeWithReserve` -/

/-- An approved request takes exactly its cost from the bucket. -/
theorem charge_approved (remaining cost reserve : Nat) (h : cost + reserve ≤ remaining) :
    chargeWithReserve remaining cost reserve + cost = remaining := by
  -- >>> GAP g5 (gate): prove it
  rw [chargeWithReserve, ite_eq_left h]
  omega
  -- <<< GAP g5

/-- A request the bucket cannot pay while keeping its reserve leaves the bucket unchanged. -/
theorem charge_refused (remaining cost reserve : Nat) (h : remaining < cost + reserve) :
    chargeWithReserve remaining cost reserve = remaining := by
  -- >>> GAP g6 (gate): prove it
  by_cases hc : cost + reserve ≤ remaining
  · omega
  · rw [chargeWithReserve, ite_eq_right hc]
  -- <<< GAP g6

end Buckets
