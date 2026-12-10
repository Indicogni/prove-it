-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DeskBookings
Rep 03: `obtain`, `exists` and `refine`. A shared office books desks by number. Each theorem has
an `∃` to use (take its witness out with `obtain`) and an `∃` to prove (name a witness with
`exists`, or build the whole answer with `refine` and leave `?_` holes for the proofs).
-/
namespace DeskBookings

/-- If some person `p` has desk `d`, then some desk `d` has person `p`: the same fact, the other
way round. -/
theorem swap_order (booked : Nat → Nat → Prop) (h : ∃ p d, booked p d) : ∃ d p, booked p d := by
  -- >>> GAP g1 (rep): take out both witnesses, then name them in the other order.
  obtain ⟨p, d, hpd⟩ := h
  exact ⟨d, p, hpd⟩
  -- <<< GAP g1

/-- Desk 0 is next to some desk that is next to another: two neighbours in a row. -/
theorem two_hops (next : Nat → Nat → Prop) (h : ∃ a, next 0 a ∧ ∃ b, next a b) :
    ∃ a b, next 0 a ∧ next a b := by
  -- >>> GAP g2 (rep): `obtain` every piece, then `refine` with both witnesses.
  obtain ⟨a, ha, b, hb⟩ := h
  refine ⟨a, b, ?_, ?_⟩
  · exact ha
  · exact hb
  -- <<< GAP g2

/-- When every free desk's right neighbour is free too, one free desk gives a free desk with a
number of the form `m + 1`. -/
theorem next_desk (free : Nat → Prop) (h : ∀ n, free n → free (n + 1)) (h0 : ∃ n, free n) :
    ∃ m, free (m + 1) := by
  -- >>> GAP g3 (rep): take out the free desk, then say which `m` works.
  obtain ⟨n, hn⟩ := h0
  exists n
  exact h n hn
  -- <<< GAP g3

/-- `swap_order` applies to one booking. -/
theorem swap_order_witness : ∃ d p, (p = 1 ∧ d = 7) :=
  swap_order (fun p d => p = 1 ∧ d = 7) ⟨1, 7, rfl, rfl⟩

/-- `two_hops` applies to a row of desks where each desk is next to the following one. -/
theorem two_hops_witness : ∃ a b, (a = 0 + 1) ∧ (b = a + 1) :=
  two_hops (fun x y => y = x + 1) ⟨1, rfl, 2, rfl⟩

/-- `next_desk` applies when the free desks are the ones numbered above 0. -/
theorem next_desk_witness : ∃ m : Nat, 0 < m + 1 :=
  next_desk (fun n => 0 < n) (fun n _ => Nat.succ_pos n) ⟨1, Nat.one_pos⟩

end DeskBookings
