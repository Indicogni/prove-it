-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Durations
Gate 41, twin: durations of work logged as hours and minutes. A pair `(h, m)` stands for `60 · h + m`
minutes, and the minutes may exceed 59, so `(1, 0)` and `(0, 60)` stand for the same duration. A
duration is a whole class of such pairs: a value of a quotient type. You write the relation that
says when two pairs stand for the same duration, addition of durations, the total in minutes,
the statements of what they do, and every proof. Nothing here models seconds, negative durations
or calendars.
-/
namespace Durations

/-- When two pairs stand for the same duration. The pair `(h, m)` stands for `60 · h + m` minutes:
`(1, 0)` and `(0, 60)` are both one hour, `(1, 30)` and `(0, 90)` both an hour and a half. The body
may use the parts `x.1`, `x.2`, `y.1`, `y.2`, numerals, arithmetic and the logic of chapters 03
to 06. -/
-- >>> GAP s1 (gate): the two pairs stand for the same duration.
def DurRel (x y : Nat × Nat) : Prop :=
  sorry -- GAP
-- <<< GAP s1

/-- Your relation is reflexive, symmetric and transitive (lesson 41-00). -/
theorem durRel_equiv : Equivalence DurRel := by
  -- >>> GAP g1 (gate): your relation is an equivalence.
  sorry -- GAP
  -- <<< GAP g1

/-- The relation packaged with its three laws. It is an `abbrev` (`@[reducible]`),
which even the cheap reducible-level comparisons of lesson 41-04 see through. -/
abbrev durSetoid : Setoid (Nat × Nat) := ⟨DurRel, durRel_equiv⟩

/-- A duration: a whole class of pairs. -/
def Duration : Type := Quotient durSetoid

/-- The duration a pair stands for: the class of the pair. -/
def mk (x : Nat × Nat) : Duration := Quotient.mk durSetoid x

/-- The empty duration, the class of `(0, 0)`. -/
def zero : Duration := mk (0, 0)

/-- One hour is sixty minutes. -/
theorem rel_ref : DurRel (1, 0) (0, 60) := by
  -- >>> GAP g2 (gate): `(1, 0)` and `(0, 60)` are related.
  sorry -- GAP
  -- <<< GAP g2

/-- Moving an hour into the minutes does not change the duration. -/
theorem rel_family : ∀ h m : Nat, DurRel (h + 1, m) (h, m + 60) := by
  -- >>> GAP g3 (gate): every pair is related to the pair with one hour moved into the minutes.
  sorry -- GAP
  -- <<< GAP g3

/-- An hour is not a minute, although both pairs have parts that add up to 1. -/
theorem kill_sum : ¬ DurRel (1, 0) (0, 1) := by
  -- >>> GAP g4 (gate): `(1, 0)` and `(0, 1)` are not related.
  sorry -- GAP
  -- <<< GAP g4

/-- No time is not an hour, although both show 0 on the minute hand. -/
theorem kill_mod : ¬ DurRel (0, 0) (1, 0) := by
  -- >>> GAP g5 (gate): `(0, 0)` and `(1, 0)` are not related.
  sorry -- GAP
  -- <<< GAP g5

/-- One more minute is a different duration. -/
theorem kill_family : ∀ m : Nat, ¬ DurRel (0, m) (0, m + 1) := by
  -- >>> GAP g6 (gate): one more minute is a different duration.
  sorry -- GAP
  -- <<< GAP g6

/-- Addition is well defined: related summands give related sums. The arguments come in the order
of `Quotient.lift₂`'s obligation: the first summands, then the second ones. -/
theorem add_respects (a₁ b₁ a₂ b₂ : Nat × Nat) (ha : DurRel a₁ a₂) (hb : DurRel b₁ b₂) :
    DurRel (a₁.1 + b₁.1, a₁.2 + b₁.2) (a₂.1 + b₂.1, a₂.2 + b₂.2) := by
  -- >>> GAP g7 (gate): related summands give related sums.
  sorry -- GAP
  -- <<< GAP g7

/-- Addition of durations: add the hours and the minutes, then take the class. -/
-- >>> GAP s2 (gate): addition of two durations.
def add : Duration → Duration → Duration :=
  sorry -- GAP
-- <<< GAP s2

/-- The total number of minutes in a duration. -/
-- >>> GAP s3 (gate): the total number of minutes in a duration.
def total : Duration → Nat :=
  sorry -- GAP
-- <<< GAP s3

-- >>> GAP helpers (gate): your lemmas, and the five statements the README names.
-- <<< GAP helpers

end Durations
