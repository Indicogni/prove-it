-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
-- Maintainer note (protected). Gate 41 twin, stage IV: the learner writes `DurRel`, `add` and
-- `total`, and states `add_mk`, `total_mk`, `add_comm`, `add_zero` and `ne_59` in `helpers`; the
-- `_meaning` checks pin each statement exactly. The kills pin `DurRel` from below and against the usual wrong answers (always true:
-- `kill_sum`; always false: `rel_ref`; a listing: `rel_family`; "same minutes modulo 60":
-- `kill_mod`); `total_mk` pins it from above, since `total` must be lifted along the learner's
-- relation and so forces related pairs to have equal totals. These checks never unfold `DurRel`:
-- every step goes through the learner's theorems and `Quotient.sound`. No bare `simp`.
namespace Durations.Hidden
open Durations

/-- Witness for `add_respects`: one hour is sixty minutes, and an hour and a half is ninety
minutes, so the hypotheses can all hold at once with pairs that are not equal. -/
-- @lesson 41-00
theorem add_respects_witness :
    DurRel ((1, 0).1 + (1, 30).1, (1, 0).2 + (1, 30).2) ((0, 60).1 + (0, 90).1, (0, 60).2 + (0, 90).2) :=
  add_respects (1, 0) (1, 30) (0, 60) (0, 90) rel_ref (rel_family 0 30)

/-- Your `add_mk` says what `add` does to the classes of any two pairs. -/
-- @lesson 41-00
theorem add_mk_meaning (a b : Nat × Nat) : add (mk a) (mk b) = mk (a.1 + b.1, a.2 + b.2) := by
  first
  | exact add_mk a b
  | exact (add_mk a b).symm

/-- Your `total_mk` says what `total` gives on the class of any pair. -/
-- @lesson 41-00
theorem total_mk_meaning (x : Nat × Nat) : total (mk x) = 60 * x.1 + x.2 := by
  first
  | exact total_mk x
  | exact (total_mk x).symm

/-- Your `add_comm` says that addition of durations is commutative. -/
-- @lesson 41-00
theorem add_comm_meaning (x y : Duration) : add x y = add y x := by
  first
  | exact add_comm x y
  | exact (add_comm x y).symm

/-- Your `add_zero` says that adding the empty duration changes nothing. -/
-- @lesson 41-00
theorem add_zero_meaning (x : Duration) : add x zero = x := by
  first
  | exact add_zero x
  | exact (add_zero x).symm

/-- Your `ne_59` says that 59 minutes are not an hour. -/
-- @lesson 41-00
theorem ne_59_meaning : mk (0, 59) ≠ mk (1, 0) := by
  first
  | exact ne_59
  | exact (ne_59).symm

-- The total of a class, computed by running `total`.
-- @lesson 41-00
#guard total (mk (1, 30)) == 90

-- The total of a sum, computed by running `add` and `total`.
-- @lesson 41-00
#guard total (add (mk (1, 30)) (mk (0, 45))) == 135

/-- An hour and a half plus three quarters of an hour is two hours and a quarter. -/
-- @lesson 41-00
theorem add_example : add (mk (1, 30)) (mk (0, 45)) = mk (2, 15) := by
  rw [add_mk_meaning]
  apply Quotient.sound
  exact durRel_equiv.symm (rel_family 1 15)

/-- The total of a sum is the sum of the totals, on one example. -/
-- @lesson 41-03
theorem total_add_example : total (add (mk (1, 30)) (mk (0, 45))) = 135 := by
  rw [add_mk_meaning, total_mk_meaning]
  rfl

/-- Durations written with the minutes over 59 have the right total. -/
-- @lesson 41-03
theorem total_overflow : total (mk (0, 90)) = total (mk (1, 30)) := by
  rw [total_mk_meaning, total_mk_meaning]
  rfl

/-- Adding a minute changes the class: addition did not collapse the quotient. -/
-- @lesson 41-05
theorem add_minute_ne : add zero (mk (0, 1)) ≠ zero := by
  intro h
  unfold zero at h
  rw [add_mk_meaning] at h
  exact kill_family 0 (durRel_equiv.symm (Quotient.exact h))

end Durations.Hidden
