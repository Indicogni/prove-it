-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DayMod7
Core 20-02-ex2m. A scheduler counts days from a fixed start, day 0, and runs a weekly job on
every day with the same weekday. Two day counts fall on the same weekday when they agree modulo
7, and that is what `==` tests here. Is this `==` reflexive and symmetric, the way equality is?
Is it equality? Nothing here models calendars, time zones or leap seconds.
-/
namespace DayMod7

/-- A day, counted from day 0. -/
structure Day where
  n : Nat
  deriving Repr

/-- Same weekday: the counts agree modulo 7. -/
instance : BEq Day where
  beq a b := a.n % 7 == b.n % 7

/-- Supplied: same weekday is transitive. -/
theorem day_trans (a b c : Day) (hab : (a == b) = true) (hbc : (b == c) = true) :
    (a == c) = true := by
  have h1 : (a.n % 7 == b.n % 7) = true := hab
  have h2 : (b.n % 7 == c.n % 7) = true := hbc
  show (a.n % 7 == c.n % 7) = true
  simp at h1 h2 ⊢
  omega

/-- Every day falls on its own weekday. -/
theorem day_refl (d : Day) : (d == d) = true := by
  -- >>> GAP g1 (core-math): show the goal as a test on remainders, then simplify.
  show (d.n % 7 == d.n % 7) = true
  simp
  -- <<< GAP g1

/-- Same weekday is symmetric. -/
theorem day_symm (a b : Day) (h : (a == b) = true) : (b == a) = true := by
  -- >>> GAP g2 (core-math): read `h` and the goal as tests on remainders, as `day_trans` does.
  have h1 : (a.n % 7 == b.n % 7) = true := h
  show (b.n % 7 == a.n % 7) = true
  simp at h1 ⊢
  omega
  -- <<< GAP g2

/-- Same weekday is not equality: no instance can promise that `==` agrees with `=`. -/
theorem day_not_lawful : ¬ LawfulBEq Day := by
  -- >>> GAP g3 (core-math): two different days a week apart.
  intro h
  have heq : (⟨8⟩ : Day) = ⟨1⟩ := h.eq_of_beq (by decide)
  cases heq
  -- <<< GAP g3

/-- With this `==`, `contains` and `∈` disagree: some list contains a day, by `==`, that is not one
of its elements. -/
theorem day_contains_not_mem : ∃ (ds : List Day) (d : Day), ds.contains d = true ∧ d ∉ ds := by
  -- >>> GAP g4 (core-math): a list and a day: `contains` says yes, membership says no.
  refine ⟨[⟨1⟩], ⟨8⟩, by decide, ?_⟩
  simp
  -- <<< GAP g4

/-- Witness: `day_symm` on day 1 and day 8, one week apart. -/
theorem day_symm_witness : ((⟨8⟩ : Day) == ⟨1⟩) = true :=
  day_symm ⟨1⟩ ⟨8⟩ (by decide)

end DayMod7
