-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Timeouts
Checkpoint 1, blank-page item. A client retries a failed request and waits between attempts.
The file fixes one retry schedule, `backoff`, and one word about timeouts, `Covers`.
Part A: four claims, each with its negation. Decide which statement of each pair is true, prove
it, and leave the other one as shipped. Part B: write the definition `Bounded` from the prose in
the README, then prove the theorems about it.
-/
namespace Timeouts

/-- The wait, in seconds, before retry `k` of a linear backoff: 2 seconds, then 3 more for each
earlier retry. -/
def backoff (k : Nat) : Nat := 3 * k + 2

/-- `Covers t w`: a client timeout of `t` seconds covers a wait of `w` seconds. -/
def Covers (t w : Nat) : Prop := w ≤ t

/-! ## Part A: prove or refute -/

/-- Claim 1: whatever timeout you name, some retry of the backoff waits longer than it. -/
theorem outgrows_each : ∀ t : Nat, ∃ k : Nat, t < backoff k := by
  -- >>> GAP g1 (gate): prove claim 1, or leave it as shipped and refute it below.
  intro t
  exists t
  unfold backoff
  omega
  -- <<< GAP g1

/-- The negation of claim 1. -/
theorem outgrows_each_neg : ¬ ∀ t : Nat, ∃ k : Nat, t < backoff k := by
  -- >>> GAP g2 (gate): refute claim 1, or leave it as shipped and prove claim 1 above.
  sorry -- GAP
  -- <<< GAP g2

/-- Claim 2: one retry of the backoff waits longer than any timeout you name. -/
theorem one_outgrows_all : ∃ k : Nat, ∀ t : Nat, t < backoff k := by
  -- >>> GAP g3 (gate): prove claim 2, or leave it as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g3

/-- The negation of claim 2. -/
theorem one_outgrows_all_neg : ¬ ∃ k : Nat, ∀ t : Nat, t < backoff k := by
  -- >>> GAP g4 (gate): refute claim 2, or leave it as shipped and prove claim 2 above.
  intro h
  apply Classical.byContradiction
  intro _
  obtain ⟨k, hk⟩ := h
  exact absurd (hk (backoff k)) (by omega)
  -- <<< GAP g4

/-- Claim 3: every wait of the backoff is an odd number of seconds, or a whole number of
4-second ticks. -/
theorem odd_or_four : ∀ k : Nat, ¬ 2 ∣ backoff k ∨ 4 ∣ backoff k := by
  -- >>> GAP g5 (gate): prove claim 3, or leave it as shipped and refute it below.
  sorry -- GAP
  -- <<< GAP g5

/-- The negation of claim 3. -/
theorem odd_or_four_neg : ¬ ∀ k : Nat, ¬ 2 ∣ backoff k ∨ 4 ∣ backoff k := by
  -- >>> GAP g6 (gate): refute claim 3, or leave it as shipped and prove claim 3 above.
  intro h
  exact absurd (h 0) (by decide)
  -- <<< GAP g6

/-- Claim 4: for any schedule `s`, retry `n + 0` and retry `0 + n` wait the same. -/
theorem zero_shift : ∀ (s : Nat → Nat) (n : Nat), s (n + 0) = s (0 + n) := by
  -- >>> GAP g7 (gate): prove claim 4, or leave it as shipped and refute it below.
  intro s n
  rw [Nat.add_zero, Nat.zero_add]
  -- <<< GAP g7

/-- The negation of claim 4. -/
theorem zero_shift_neg : ¬ ∀ (s : Nat → Nat) (n : Nat), s (n + 0) = s (0 + n) := by
  -- >>> GAP g8 (gate): refute claim 4, or leave it as shipped and prove claim 4 above.
  sorry -- GAP
  -- <<< GAP g8

/-! ## Part B: a definition from prose

A retry schedule is a function `s : Nat → Nat`: `s k` is the wait, in seconds, before retry `k`.
The README says in words when a schedule is bounded. -/

/-- `Bounded s`: the property of a retry schedule `s` that the README describes in words. -/
-- >>> GAP s1 (gate): write the definition from the README's prose; use `Covers`.
def Bounded (s : Nat → Nat) : Prop :=
  ∃ t : Nat, ∀ k : Nat, Covers t (s k)
-- <<< GAP s1

/-- Always 30 seconds. -/
def flat (_ : Nat) : Nat := 30

/-- Round robin over waits of 1, 2, 3 and 4 seconds. -/
def cycle (k : Nat) : Nat := k % 4 + 1

/-- Always `c` seconds. -/
def cappedAt (c _ : Nat) : Nat := c

/-- One second before retry 0, then one second more for each retry. -/
def stepUp (k : Nat) : Nat := k + 1

/-- Twice the retry number, plus one second. -/
def twice (k : Nat) : Nat := 2 * k + 1

/-- `c + 1` seconds before retry 0, then one second more for each retry. -/
def ramp (c k : Nat) : Nat := k + c + 1

/-- A schedule that always waits 30 seconds is bounded. -/
theorem bounded_flat : Bounded flat := by
  -- >>> GAP g9 (gate): prove it from your definition.
  exists 30
  intro k
  unfold Covers flat
  omega
  -- <<< GAP g9

/-- The round robin over 1 to 4 seconds is bounded. -/
theorem bounded_cycle : Bounded cycle := by
  -- >>> GAP g10 (gate): prove it from your definition.
  exists 4
  intro k
  unfold Covers cycle
  omega
  -- <<< GAP g10

/-- Every constant schedule is bounded. -/
theorem bounded_cappedAt : ∀ c : Nat, Bounded (cappedAt c) := by
  -- >>> GAP g11 (gate): prove it from your definition, for every c.
  intro c
  exists c
  intro k
  unfold Covers cappedAt
  omega
  -- <<< GAP g11

/-- The linear backoff is not bounded. -/
theorem not_bounded_backoff : ¬ Bounded backoff := by
  -- >>> GAP g12 (gate): refute it from your definition.
  rintro ⟨t, ht⟩
  exact absurd (ht t) (by unfold Covers backoff; omega)
  -- <<< GAP g12

/-- One second more for each retry is not bounded. -/
theorem not_bounded_stepUp : ¬ Bounded stepUp := by
  -- >>> GAP g13 (gate): refute it from your definition.
  rintro ⟨t, ht⟩
  exact absurd (ht t) (by unfold Covers stepUp; omega)
  -- <<< GAP g13

/-- Twice the retry number, plus one, is not bounded. -/
theorem not_bounded_twice : ¬ Bounded twice := by
  -- >>> GAP g14 (gate): refute it from your definition.
  rintro ⟨t, ht⟩
  exact absurd (ht t) (by unfold Covers twice; omega)
  -- <<< GAP g14

/-- No ramp is bounded, wherever it starts. -/
theorem not_bounded_ramp : ∀ c : Nat, ¬ Bounded (ramp c) := by
  -- >>> GAP g15 (gate): refute it from your definition, for every c.
  intro c
  rintro ⟨t, ht⟩
  exact absurd (ht t) (by unfold Covers ramp; omega)
  -- <<< GAP g15

/-- A bounded schedule has one timeout that covers its first three waits. -/
theorem bounded_first_three (s : Nat → Nat) (h : Bounded s) :
    ∃ t : Nat, Covers t (s 0) ∧ Covers t (s 1) ∧ Covers t (s 2) := by
  -- >>> GAP g16 (gate): use your definition of Bounded in h.
  obtain ⟨t, ht⟩ := h
  exact ⟨t, ht 0, ht 1, ht 2⟩
  -- <<< GAP g16

/-- A schedule that outgrows every timeout is not bounded. -/
theorem not_bounded_of_outgrows (s : Nat → Nat) (h : ∀ t : Nat, ∃ k : Nat, t < s k) :
    ¬ Bounded s := by
  -- >>> GAP g17 (gate): refute it from your definition and h.
  rintro ⟨t, ht⟩
  obtain ⟨k, hk⟩ := h t
  exact absurd (ht k) (by unfold Covers; omega)
  -- <<< GAP g17

end Timeouts
