-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Connections
Checkpoint CP3-S, blank-page item, twin (code). A connection manager picks a free local port for
each outgoing connection from a list of candidate ports, and arms a timer, counted in ticks of
10 ms, that wakes it at a reconnect deadline. Part A: you write `spec`, what any port picker must
do, and prove it for the supplied `freePort`. Part B: you repair the tick count, which wraps at
64 bits, and prove the repair right for every pair of times. The task is in `README.md` next to
this file.
-/
namespace Connections

/-! ## Part A: a free port -/

/-- The first port of `candidates` that is not in `used`; `none` when every candidate is in use. -/
def freePort (used : List Nat) : List Nat → Option Nat
  | [] => none
  | p :: rest => if p ∈ used then freePort used rest else some p

-- >>> GAP s1 (checkpoint): sound, and complete, for every list of used ports and every list of candidates
def spec (f : List Nat → List Nat → Option Nat) : Prop :=
  ∀ q : List Nat × List Nat,
    ∀ p ∈ q.2, ¬ p ∈ q.1 → ∃ p' ∈ q.2, ¬ p' ∈ q.1 ∧ f q.1 q.2 = some p'
-- <<< GAP s1

/-! ## Part B: the reconnect timer -/

/-- The shipped tick count: the ticks of 10 ms from `now` until `deadline`, rounded up. The
difference and the sum are computed at 64 bits. -/
def ticksNaive (deadline now : UInt64) : UInt64 := (deadline - now + 9) / 10

-- >>> GAP s2 (checkpoint): the tick count at 64 bits, 0 once the deadline has passed
def ticks (deadline now : UInt64) : UInt64 :=
  if now < deadline then (deadline - now - 1) / 10 + 1 else 0
-- <<< GAP s2

-- >>> GAP helpers (checkpoint): your own lemmas; you may leave this region empty
theorem refOK (q : List Nat × List Nat) :
    (freePort q.1 q.2 = none ∨ ∃ p ∈ q.2, ¬ p ∈ q.1 ∧ freePort q.1 q.2 = some p) ∧
      (∀ p ∈ q.2, ¬ p ∈ q.1 → freePort q.1 q.2 ≠ none) := by
  revert q
  intro q
  obtain ⟨used, cs⟩ := q
  induction cs with
  | nil => simp [freePort]
  | cons p rest ih =>
    by_cases h : p ∈ used
    · simp only [freePort, h]
      obtain ⟨ih1, ih2⟩ := ih
      constructor
      · rcases ih1 with h1 | ⟨p', hp', hpu, hf⟩
        · exact Or.inl h1
        · exact Or.inr ⟨p', List.mem_cons.mpr (Or.inr hp'), hpu, hf⟩
      · intro p' hp' hpu
        rcases List.mem_cons.mp hp' with h3 | h3
        · subst h3
          exact absurd h hpu
        · exact ih2 p' h3 hpu
    · simp only [freePort, h]
      constructor
      · exact Or.inr ⟨p, List.mem_cons.mpr (Or.inl rfl), h, rfl⟩
      · intro _ _ _ hnone
        cases hnone
-- <<< GAP helpers

theorem spec_ref : spec freePort := by
  -- >>> GAP g1 (checkpoint): prove your statement for `freePort`
  intro q p hp hpu
  obtain ⟨h1, h2⟩ := refOK q
  rcases h1 with h | h
  · exact absurd h (h2 p hp hpu)
  · exact h
  -- <<< GAP g1

theorem ticksNaive_wraps :
    ∃ deadline now : UInt64, now ≤ deadline ∧
      (ticksNaive deadline now).toNat * 10 < deadline.toNat - now.toNat := by
  -- >>> GAP g2 (checkpoint): a deadline not yet passed whose shipped tick count is too small
  exact ⟨0xFFFF_FFFF_FFFF_FFFF, 0, by decide⟩
  -- <<< GAP g2

theorem ticks_toNat (deadline now : UInt64) :
    (ticks deadline now).toNat = (deadline.toNat - now.toNat + 9) / 10 := by
  -- >>> GAP g3 (checkpoint): your tick count is the time left, rounded up, or 0, for every pair of times
  have hd := UInt64.toNat_lt deadline
  have h0 : (0 : UInt64).toNat = 0 := rfl
  have h1 : (1 : UInt64).toNat = 1 := rfl
  have h10 : (10 : UInt64).toNat = 10 := rfl
  unfold ticks
  split
  · next hlt =>
    rw [UInt64.lt_iff_toNat_lt] at hlt
    have hle : now ≤ deadline := by
      rw [UInt64.le_iff_toNat_le]
      omega
    have hsub := UInt64.toNat_sub_of_le deadline now hle
    have hle1 : (1 : UInt64) ≤ deadline - now := by
      rw [UInt64.le_iff_toNat_le, hsub, h1]
      omega
    rw [UInt64.toNat_add, UInt64.toNat_div, UInt64.toNat_sub_of_le (deadline - now) 1 hle1, hsub, h1, h10]
    omega
  · next hlt =>
    rw [UInt64.lt_iff_toNat_lt] at hlt
    rw [h0]
    omega
  -- <<< GAP g3

end Connections
