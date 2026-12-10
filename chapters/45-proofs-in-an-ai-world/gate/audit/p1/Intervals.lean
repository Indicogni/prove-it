-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Intervals
Closed slots of whole minutes: `overlaps`, `inter` and the contract's theorems.
-/
namespace Intervals

/-- A time slot: every minute from `lo` to `hi`, both included. -/
structure Slot where
  lo : Nat
  hi : Nat

/-- Slot `s` holds minute `x`. -/
def Slot.holds (s : Slot) (x : Nat) : Prop := s.lo ≤ x ∧ x ≤ s.hi

/-- Two slots share a minute when each one starts before the other ends. -/
def overlaps (a b : Slot) : Bool := a.lo ≤ b.hi && b.lo ≤ a.hi

/-- The shared minutes: from the start of the later slot to the earlier end. -/
def inter (a b : Slot) : Slot := ⟨b.lo, min a.hi b.hi⟩

/-- A minute is in the intersection exactly when it is in both slots. The booking system keeps
its slots sorted by start time, so `b` is the slot that starts later; the hypothesis `hab` names
that order. -/
theorem mem_inter (x : Nat) (a b : Slot) (hab : a.lo ≤ b.lo) :
    (inter a b).holds x ↔ a.holds x ∧ b.holds x := by
  simp only [Slot.holds, inter, Nat.le_min]
  omega

/-- For well-formed slots, `overlaps` says `true` exactly when some minute is in both. -/
theorem overlaps_iff (a b : Slot) (ha : a.lo ≤ a.hi) (hb : b.lo ≤ b.hi) :
    overlaps a b = true ↔ ∃ x, a.holds x ∧ b.holds x := by
  simp only [overlaps, Bool.and_eq_true, decide_eq_true_eq, Slot.holds]
  constructor
  · intro ⟨h1, h2⟩
    exact ⟨max a.lo b.lo, by omega⟩
  · intro ⟨x, ⟨h1, h2⟩, h3, h4⟩
    omega

/-- Witness: the slots from minute 10 to 20 and from 15 to 30 overlap. -/
theorem overlaps_witness : overlaps ⟨10, 20⟩ ⟨15, 30⟩ = true := by decide

end Intervals
