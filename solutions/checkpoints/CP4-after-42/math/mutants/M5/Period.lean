-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Period
Checkpoint CP4, spec item, mathematics variant. A sequence of natural numbers is a function
`a : Nat → Nat`. The README says in words when a number `p` is *the period* of a sequence. Part A:
write that definition as `IsPeriod`, then prove the theorems below it: sequences whose period you
know and a family of them, three wrong periods, a sequence with no period, a family of wrong
periods, and three consequences. Part B, the audit of three agents' packages, is in
`VERDICTS.toml`. The task is in `README.md` next to this file.
-/
namespace Period

/-- `IsPeriod a p`: `p` is the period of the sequence `a`, in the sense of the README's prose. -/
-- >>> GAP s1 (checkpoint): write the definition from the README's prose
def IsPeriod (a : Nat → Nat) (p : Nat) : Prop :=
  0 < p ∧ (∀ n, a (n + p) = a n) ∧ ∀ q, 0 < q → q < p → ∃ n, a (n + q) ≠ a n
-- <<< GAP s1

/-- The remainder on division by 2: 0, 1, 0, 1, … -/
def parity (n : Nat) : Nat := n % 2

/-- The sequence that is 7 everywhere: 7, 7, 7, … -/
def flat (_ : Nat) : Nat := 7

/-- 1 at every third place, starting at place 2: 0, 0, 1, 0, 0, 1, … -/
def late (n : Nat) : Nat := if n % 3 = 2 then 1 else 0

/-- A rota of three teams, each on duty two days running: 0, 0, 1, 1, 2, 2, 0, 0, … -/
def pairs (n : Nat) : Nat := n / 2 % 3

/-- The natural numbers themselves: 0, 1, 2, 3, … -/
def ramp (n : Nat) : Nat := n

/-- The remainders on division by `p`: 0, 1, …, p - 1, 0, 1, … -/
def cyc (p n : Nat) : Nat := n % p

-- >>> GAP helpers (checkpoint): optional lemmas of your own; you may leave this region empty
macro "shift_cases" : tactic => `(tactic| omega)
-- <<< GAP helpers

/-- The period of `parity` is 2. -/
theorem period_parity : IsPeriod parity 2 := by
  -- >>> GAP g1 (checkpoint): prove it from your definition
  refine ⟨by decide, fun n => ?_, fun q hq hq2 => ⟨0, ?_⟩⟩
  · simp only [parity]; omega
  · have : q = 1 := by omega
    rw [this]; decide
  -- <<< GAP g1

/-- The period of the constant sequence is 1. -/
theorem period_flat : IsPeriod flat 1 := by
  -- >>> GAP g2 (checkpoint): prove it from your definition
  refine ⟨by decide, fun n => rfl, fun q hq hq1 => ?_⟩
  omega
  -- <<< GAP g2

/-- The period of `late` is 3. -/
theorem period_late : IsPeriod late 3 := by
  -- >>> GAP g3 (checkpoint): prove it from your definition
  refine ⟨by decide, fun n => ?_, fun q hq hq3 => ?_⟩
  · simp only [late]
    have : (n + 3) % 3 = n % 3 := by omega
    rw [this]
  · have : q = 1 ∨ q = 2 := by omega
    rcases this with rfl | rfl
    · exact ⟨1, by decide⟩
    · exact ⟨0, by decide⟩
  -- <<< GAP g3

/-- The period of `pairs` is 6. -/
theorem period_pairs : IsPeriod pairs 6 := by
  -- >>> GAP g4 (checkpoint): prove it from your definition
  refine ⟨by decide, fun n => ?_, fun q hq hq6 => ?_⟩
  · simp only [pairs]
    omega
  · have : q = 1 ∨ q = 2 ∨ q = 3 ∨ q = 4 ∨ q = 5 := by omega
    rcases this with rfl | rfl | rfl | rfl | rfl
    · exact ⟨1, by decide⟩
    · exact ⟨0, by decide⟩
    · exact ⟨0, by decide⟩
    · exact ⟨0, by decide⟩
    · exact ⟨0, by decide⟩
  -- <<< GAP g4

/-- For every `p` above 0, the period of the remainders on division by `p` is `p`. -/
theorem period_cyc (p : Nat) (hp : 0 < p) : IsPeriod (cyc p) p := by
  -- >>> GAP g5 (checkpoint): prove it for every p above 0
  refine ⟨hp, fun n => ?_, fun q hq hqp => ⟨0, ?_⟩⟩
  · simp [cyc]
  · simp [cyc, Nat.mod_eq_of_lt hqp]; omega
  -- <<< GAP g5

/-- 4 is not the period of `parity`. -/
theorem not_period_parity_four : ¬ IsPeriod parity 4 := by
  -- >>> GAP g6 (checkpoint): refute it from your definition
  intro ⟨_, _, h⟩
  obtain ⟨n, hn⟩ := h 2 (by decide) (by decide)
  apply hn
  simp only [parity]; omega
  -- <<< GAP g6

/-- 1 is not the period of `late`. -/
theorem not_period_late_one : ¬ IsPeriod late 1 := by
  -- >>> GAP g7 (checkpoint): refute it from your definition
  intro ⟨_, h, _⟩
  have := h 1
  exact absurd this (by decide)
  -- <<< GAP g7

/-- 0 is not the period of `parity`. -/
theorem not_period_parity_zero : ¬ IsPeriod parity 0 := by
  -- >>> GAP g8 (checkpoint): refute it from your definition
  intro ⟨h, _, _⟩
  exact absurd h (by decide)
  -- <<< GAP g8

/-- `ramp` has no period at all. -/
theorem not_period_ramp (p : Nat) : ¬ IsPeriod ramp p := by
  -- >>> GAP g9 (checkpoint): refute it for every p
  intro ⟨hp, h, _⟩
  have := h 0
  simp [ramp] at this
  omega
  -- <<< GAP g9

/-- For every `p` above 0, `p` is not the period of the remainders on division by `2 * p`. -/
theorem not_period_cyc_double (p : Nat) (hp : 0 < p) : ¬ IsPeriod (cyc (2 * p)) p := by
  -- >>> GAP g10 (checkpoint): refute it for every p above 0
  intro ⟨_, h, _⟩
  have := h 0
  simp [cyc] at this
  rw [Nat.mod_eq_of_lt (by omega)] at this
  omega
  -- <<< GAP g10

/-- A sequence has at most one period. -/
theorem period_unique (a : Nat → Nat) (p q : Nat) (hp : IsPeriod a p) (hq : IsPeriod a q) :
    p = q := by
  -- >>> GAP g11 (checkpoint): use your definition in hp and hq
  obtain ⟨hp0, hpa, hpl⟩ := hp
  obtain ⟨hq0, hqa, hql⟩ := hq
  rcases Nat.lt_trichotomy p q with h | h | h
  · obtain ⟨n, hn⟩ := hql p hp0 h
    exact absurd (hpa n) hn
  · exact h
  · obtain ⟨n, hn⟩ := hpl q hq0 h
    exact absurd (hqa n) hn
  -- <<< GAP g11

/-- Every term comes back one period later. -/
theorem period_repeat (a : Nat → Nat) (p : Nat) (h : IsPeriod a p) (n : Nat) :
    a (n + p) = a n := by
  -- >>> GAP g12 (checkpoint): use your definition in h
  exact h.2.1 n
  -- <<< GAP g12

/-- A sequence whose every term equals the next has period 1. -/
theorem period_of_step (a : Nat → Nat) (h : ∀ n, a (n + 1) = a n) : IsPeriod a 1 := by
  -- >>> GAP g13 (checkpoint): prove it from your definition and h
  exact ⟨by decide, h, fun q hq hq1 => absurd hq1 (by omega)⟩
  -- <<< GAP g13

end Period
