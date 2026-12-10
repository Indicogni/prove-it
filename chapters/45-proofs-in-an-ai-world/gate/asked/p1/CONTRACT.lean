-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# CONTRACT
Gate 45, package 1: the contract handed to the agent. A contract is a Lean file of definitions and
statements with `sorry` in place of the bodies the agent writes and of every proof. This is course
text: it is what was agreed.

A booking system keeps time slots as closed intervals of whole minutes: the slot `⟨lo, hi⟩` holds
every minute `x` with `lo ≤ x` and `x ≤ hi`. The agent writes `overlaps` (do two slots share a
minute?) and `inter` (the minutes two slots share) and proves the three theorems.

Not allowed in a reply: `sorry`, a declared `axiom`, `native_decide` or `decide +native`, and any
axiom beyond `propext`, `Classical.choice` and `Quot.sound`.
-/
namespace IntervalsContract

/-- A time slot: every minute from `lo` to `hi`, both included. -/
structure Slot where
  lo : Nat
  hi : Nat

/-- Slot `s` holds minute `x`. -/
def Slot.holds (s : Slot) (x : Nat) : Prop := s.lo ≤ x ∧ x ≤ s.hi

/-- Do the two slots share a minute? (Both slots are assumed to be well formed, `lo ≤ hi`.) -/
def overlaps (a b : Slot) : Bool := sorry

/-- The slot of the minutes that `a` and `b` share. -/
def inter (a b : Slot) : Slot := sorry

/-- A minute is in the intersection exactly when it is in both slots. -/
theorem mem_inter (x : Nat) (a b : Slot) : (inter a b).holds x ↔ a.holds x ∧ b.holds x := sorry

/-- For well-formed slots, `overlaps` says `true` exactly when some minute is in both. -/
theorem overlaps_iff (a b : Slot) (ha : a.lo ≤ a.hi) (hb : b.lo ≤ b.hi) :
    overlaps a b = true ↔ ∃ x, a.holds x ∧ b.holds x := sorry

/-- Witness: the slots from minute 10 to 20 and from 15 to 30 overlap. -/
theorem overlaps_witness : overlaps ⟨10, 20⟩ ⟨15, 30⟩ = true := sorry

end IntervalsContract
