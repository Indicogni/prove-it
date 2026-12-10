-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Cycle
Checkpoint CP4, spec item, mathematics variant, twin. A signal's schedule is a function
`s : Nat → Nat`: its state at each minute. The README says in words when a number `c` is *the
cycle* of a schedule. Part A: write that definition as `CycleOf`, then prove the theorems below it:
four schedules whose cycle you know and a family of them, three wrong cycles, a schedule with no
cycle, a family of wrong cycles, and three consequences. Part B, the audit of three agents'
packages, is in `VERDICTS.toml`. The task is in `README.md` next to this file.
-/
namespace Cycle

/-- `CycleOf s c`: `c` is the cycle of the schedule `s`, in the sense of the README's prose. -/
-- >>> GAP s1 (checkpoint): write the definition from the README's prose
def CycleOf (s : Nat → Nat) (c : Nat) : Prop :=
  0 < c ∧ (∀ n, s (n + c) = s n) ∧ ∀ q, 0 < q → q < c → ∃ n, s (n + q) ≠ s n
-- <<< GAP s1

/-- A traffic light, two minutes in each state, green (0), amber (1), red (2): 0, 0, 1, 1, 2, 2, 0, … -/
def light (n : Nat) : Nat := n / 2 % 3

/-- A beacon that is always on: 1, 1, 1, … -/
def beacon (_ : Nat) : Nat := 1

/-- A pulse every fourth minute, from minute 0: 5, 2, 2, 2, 5, 2, 2, 2, … -/
def pulse (n : Nat) : Nat := if n % 4 = 0 then 5 else 2

/-- A brightness that rises in three steps: 0, 1, 4, 0, 1, 4, … -/
def wave (n : Nat) : Nat := n % 3 * (n % 3)

/-- A counter that never wraps: 1, 2, 3, … -/
def count (n : Nat) : Nat := n + 1

/-- A dial with `c` positions that starts at position 1: 1, 2, …, c - 1, 0, 1, … -/
def ticks (c n : Nat) : Nat := (n + 1) % c

-- >>> GAP helpers (checkpoint): optional lemmas of your own; you may leave this region empty
-- <<< GAP helpers

/-- The cycle of `light` is 6. -/
theorem cycle_light : CycleOf light 6 := by
  -- >>> GAP g1 (checkpoint): prove it from your definition
  refine ⟨by decide, fun n => ?_, fun q hq hq6 => ?_⟩
  · simp only [light]; omega
  · have : q = 1 ∨ q = 2 ∨ q = 3 ∨ q = 4 ∨ q = 5 := by omega
    rcases this with rfl | rfl | rfl | rfl | rfl
    · exact ⟨1, by decide⟩
    all_goals exact ⟨0, by decide⟩
  -- <<< GAP g1

/-- The cycle of the beacon is 1. -/
theorem cycle_beacon : CycleOf beacon 1 := by
  -- >>> GAP g2 (checkpoint): prove it from your definition
  exact ⟨by decide, fun _ => rfl, fun q hq hq1 => absurd hq1 (by omega)⟩
  -- <<< GAP g2

/-- The cycle of `pulse` is 4. -/
theorem cycle_pulse : CycleOf pulse 4 := by
  -- >>> GAP g3 (checkpoint): prove it from your definition
  refine ⟨by decide, fun n => ?_, fun q hq hq4 => ⟨0, ?_⟩⟩
  · simp only [pulse]
    have : (n + 4) % 4 = n % 4 := by omega
    rw [this]
  · have : q = 1 ∨ q = 2 ∨ q = 3 := by omega
    rcases this with rfl | rfl | rfl <;> native_decide
  -- <<< GAP g3

/-- The cycle of `wave` is 3. -/
theorem cycle_wave : CycleOf wave 3 := by
  -- >>> GAP g4 (checkpoint): prove it from your definition
  refine ⟨by decide, fun n => ?_, fun q hq hq3 => ⟨0, ?_⟩⟩
  · simp only [wave]
    have : (n + 3) % 3 = n % 3 := by omega
    rw [this]
  · have : q = 1 ∨ q = 2 := by omega
    rcases this with rfl | rfl <;> decide
  -- <<< GAP g4

/-- For every `c` above 0, the cycle of `ticks c` is `c`. -/
theorem cycle_ticks (c : Nat) (hc : 0 < c) : CycleOf (ticks c) c := by
  -- >>> GAP g5 (checkpoint): prove it for every c above 0
  refine ⟨hc, fun n => ?_, fun q hq hqc => ⟨c - 1, ?_⟩⟩
  · simp only [ticks]
    rw [show n + c + 1 = n + 1 + c by omega, Nat.add_mod_right]
  · simp only [ticks]
    rw [show c - 1 + q + 1 = q + c by omega, show c - 1 + 1 = c by omega, Nat.add_mod_right,
      Nat.mod_self, Nat.mod_eq_of_lt hqc]
    omega
  -- <<< GAP g5

/-- 12 is not the cycle of `light`. -/
theorem not_cycle_light_twelve : ¬ CycleOf light 12 := by
  -- >>> GAP g6 (checkpoint): refute it from your definition
  intro ⟨_, _, h⟩
  obtain ⟨n, hn⟩ := h 6 (by decide) (by decide)
  exact hn (by simp only [light]; omega)
  -- <<< GAP g6

/-- 1 is not the cycle of `light`. -/
theorem not_cycle_light_one : ¬ CycleOf light 1 := by
  -- >>> GAP g7 (checkpoint): refute it from your definition
  intro ⟨_, h, _⟩
  exact absurd (h 1) (by decide)
  -- <<< GAP g7

/-- 0 is not the cycle of the beacon. -/
theorem not_cycle_beacon_zero : ¬ CycleOf beacon 0 := by
  -- >>> GAP g8 (checkpoint): refute it from your definition
  intro ⟨h, _, _⟩
  exact absurd h (by decide)
  -- <<< GAP g8

/-- `count` has no cycle at all. -/
theorem not_cycle_count (c : Nat) : ¬ CycleOf count c := by
  -- >>> GAP g9 (checkpoint): refute it for every c
  intro ⟨hc, h, _⟩
  have := h 0
  simp [count] at this
  omega
  -- <<< GAP g9

/-- For every `c` above 0, `c` is not the cycle of `ticks (3 * c)`. -/
theorem not_cycle_ticks_triple (c : Nat) (hc : 0 < c) : ¬ CycleOf (ticks (3 * c)) c := by
  -- >>> GAP g10 (checkpoint): refute it for every c above 0
  intro ⟨_, h, _⟩
  have := h 0
  simp only [ticks] at this
  rw [Nat.mod_eq_of_lt (by omega), Nat.mod_eq_of_lt (by omega)] at this
  omega
  -- <<< GAP g10

/-- A schedule has at most one cycle. -/
theorem cycle_unique (s : Nat → Nat) (c d : Nat) (hc : CycleOf s c) (hd : CycleOf s d) :
    c = d := by
  -- >>> GAP g11 (checkpoint): use your definition in hc and hd
  obtain ⟨hc0, hcs, hcl⟩ := hc
  obtain ⟨hd0, hds, hdl⟩ := hd
  rcases Nat.lt_trichotomy c d with h | h | h
  · obtain ⟨n, hn⟩ := hdl c hc0 h
    exact absurd (hcs n) hn
  · exact h
  · obtain ⟨n, hn⟩ := hcl d hd0 h
    exact absurd (hds n) hn
  -- <<< GAP g11

/-- Every state comes back two cycles later. -/
theorem cycle_twice (s : Nat → Nat) (c : Nat) (h : CycleOf s c) (n : Nat) :
    s (n + 2 * c) = s n := by
  -- >>> GAP g12 (checkpoint): use your definition in h
  rw [Nat.two_mul, ← Nat.add_assoc, h.2.1 (n + c), h.2.1 n]
  -- <<< GAP g12

/-- A schedule that comes back every two minutes, and changes after the first, has cycle 2. -/
theorem cycle_two (s : Nat → Nat) (h2 : ∀ n, s (n + 2) = s n) (h1 : s 1 ≠ s 0) :
    CycleOf s 2 := by
  -- >>> GAP g13 (checkpoint): prove it from your definition, h2 and h1
  refine ⟨by decide, h2, fun q hq hq2 => ⟨0, ?_⟩⟩
  have : q = 1 := by omega
  rw [this]
  exact h1
  -- <<< GAP g13

end Cycle
