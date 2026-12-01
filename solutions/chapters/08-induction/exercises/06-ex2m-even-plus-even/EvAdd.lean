-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvAdd
Core item for lesson 08-06, math lens: the sum of two even numbers is even, by induction on the
rules. `ev_double`, the worked proof of the lesson, is supplied as a model. The file says nothing
about `isEven` or about `2 ∣ n`.
-/
namespace EvAdd

/-- Evenness as rules: 0 is even, and if `n` is even then so is `n + 2`. -/
inductive Ev : Nat → Prop where
  | zero : Ev 0
  | add_two (n : Nat) (h : Ev n) : Ev (n + 2)

/-- Model: induction on a proof of `Ev n`, one case per rule. -/
theorem ev_double (n : Nat) (h : Ev n) : ∃ k, n = 2 * k := by
  induction h with
  | zero => exact ⟨0, by rfl⟩
  | add_two m hm ih =>
    obtain ⟨j, hj⟩ := ih
    exact ⟨j + 1, by omega⟩

/-- If `m` and `n` are even, so is `m + n`. -/
theorem ev_add (m n : Nat) (hm : Ev m) (hn : Ev n) : Ev (m + n) := by
  -- >>> GAP g1 (core): choose which proof to induct on, then handle one case per rule.
  induction hn with
  | zero => exact hm
  | add_two k hk ih =>
    apply Ev.add_two
    exact ih
  -- <<< GAP g1

/-- Witness: `ev_add` applied to derivations of `Ev 2` and `Ev 4`. -/
theorem ev_add_witness : Ev 6 :=
  ev_add 2 4 (Ev.add_two 0 Ev.zero) (Ev.add_two 2 (Ev.add_two 0 Ev.zero))

end EvAdd
