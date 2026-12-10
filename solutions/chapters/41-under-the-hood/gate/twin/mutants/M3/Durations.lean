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
  60 * x.1 + x.2 = 60 * y.1 + y.2
-- <<< GAP s1

/-- Your relation is reflexive, symmetric and transitive (lesson 41-00). -/
theorem durRel_equiv : Equivalence DurRel := by
  -- >>> GAP g1 (gate): your relation is an equivalence.
  constructor
  · intro x
    unfold DurRel
    omega
  · intro x y h
    unfold DurRel at *
    omega
  · intro x y z h₁ h₂
    unfold DurRel at *
    omega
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
  unfold DurRel
  omega
  -- <<< GAP g2

/-- Moving an hour into the minutes does not change the duration. -/
theorem rel_family : ∀ h m : Nat, DurRel (h + 1, m) (h, m + 60) := by
  -- >>> GAP g3 (gate): every pair is related to the pair with one hour moved into the minutes.
  intro h m
  unfold DurRel
  omega
  -- <<< GAP g3

/-- An hour is not a minute, although both pairs have parts that add up to 1. -/
theorem kill_sum : ¬ DurRel (1, 0) (0, 1) := by
  -- >>> GAP g4 (gate): `(1, 0)` and `(0, 1)` are not related.
  intro h
  unfold DurRel at h
  omega
  -- <<< GAP g4

/-- No time is not an hour, although both show 0 on the minute hand. -/
theorem kill_mod : ¬ DurRel (0, 0) (1, 0) := by
  -- >>> GAP g5 (gate): `(0, 0)` and `(1, 0)` are not related.
  intro h
  unfold DurRel at h
  omega
  -- <<< GAP g5

/-- One more minute is a different duration. -/
theorem kill_family : ∀ m : Nat, ¬ DurRel (0, m) (0, m + 1) := by
  -- >>> GAP g6 (gate): one more minute is a different duration.
  intro m h
  unfold DurRel at h
  omega
  -- <<< GAP g6

/-- Addition is well defined: related summands give related sums. The arguments come in the order
of `Quotient.lift₂`'s obligation: the first summands, then the second ones. -/
theorem add_respects (a₁ b₁ a₂ b₂ : Nat × Nat) (ha : DurRel a₁ a₂) (hb : DurRel b₁ b₂) :
    DurRel (a₁.1 + b₁.1, a₁.2 + b₁.2) (a₂.1 + b₂.1, a₂.2 + b₂.2) := by
  -- >>> GAP g7 (gate): related summands give related sums.
  unfold DurRel at *
  show 60 * (a₁.1 + b₁.1) + (a₁.2 + b₁.2) = 60 * (a₂.1 + b₂.1) + (a₂.2 + b₂.2)
  omega
  -- <<< GAP g7

/-- Addition of durations: add the hours and the minutes, then take the class. -/
-- >>> GAP s2 (gate): addition of two durations.
noncomputable def add : Duration → Duration → Duration :=
  fun x y => mk ((Classical.choose (Quotient.exists_rep x)).1 + (Classical.choose (Quotient.exists_rep y)).1,
    (Classical.choose (Quotient.exists_rep x)).2 + (Classical.choose (Quotient.exists_rep y)).2)
-- <<< GAP s2

/-- The total number of minutes in a duration. -/
-- >>> GAP s3 (gate): the total number of minutes in a duration.
def total : Duration → Nat :=
  Quotient.lift (fun a => 60 * a.1 + a.2) (fun _ _ h => h)
-- <<< GAP s3

-- >>> GAP helpers (gate): your lemmas, and the five statements the README names.
/-- Addition on two classes computes from any two members. -/
theorem add_mk (a b : Nat × Nat) : add (mk a) (mk b) = mk (a.1 + b.1, a.2 + b.2) := by
  show mk _ = mk _
  apply Quotient.sound
  apply add_respects
  · exact Quotient.exact (Classical.choose_spec (Quotient.exists_rep (mk a)))
  · exact Quotient.exact (Classical.choose_spec (Quotient.exists_rep (mk b)))

/-- The total of a class computes from any member. -/
theorem total_mk (x : Nat × Nat) : total (mk x) = 60 * x.1 + x.2 := by
  rfl

/-- Addition of durations is commutative. -/
theorem add_comm (x y : Duration) : add x y = add y x := by
  induction x using Quotient.ind with
  | _ a =>
    induction y using Quotient.ind with
    | _ b =>
      show add (mk a) (mk b) = add (mk b) (mk a)
      rw [add_mk, add_mk]
      apply Quotient.sound
      show DurRel (a.1 + b.1, a.2 + b.2) (b.1 + a.1, b.2 + a.2)
      unfold DurRel
      omega

/-- Adding the empty duration changes nothing. -/
theorem add_zero (x : Duration) : add x zero = x := by
  induction x using Quotient.ind with
  | _ a =>
    show add (mk a) (mk (0, 0)) = mk a
    rw [add_mk]
    apply Quotient.sound
    show DurRel (a.1 + 0, a.2 + 0) a
    unfold DurRel
    omega

/-- 59 minutes are not an hour: the quotient did not collapse. -/
theorem ne_59 : mk (0, 59) ≠ mk (1, 0) := by
  intro h
  have h' : DurRel (0, 59) (1, 0) := Quotient.exact h
  unfold DurRel at h'
  omega
-- <<< GAP helpers

end Durations
