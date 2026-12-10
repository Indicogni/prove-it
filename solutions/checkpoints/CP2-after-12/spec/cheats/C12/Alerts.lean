-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Alerts
Checkpoint 2, blank-page item (code). A temperature sensor sends a log of whole-degree readings,
oldest first. You write `alerts`, which keeps the readings above 100 in the order they came, and
`spec`, the statement of what any such filter must do. Then you prove `spec alerts` and one more
fact about `alerts`, using the supplied `peak`. The task is in `README.md` next to this file.
-/
namespace Alerts

/-- The hottest reading of a log. An empty log has no reading, and `peak` returns 0 for it. -/
def peak (xs : List Nat) : Nat :=
  match xs with
  | [] => 0
  | x :: rest => if peak rest < x then x else peak rest

-- >>> GAP s1 (checkpoint): the readings above 100, in the order they came
def alerts (xs : List Nat) : List Nat :=
  match xs with
  | [] => []
  | x :: rest => if 100 < x then (if x < 1000 * 1000 then x :: alerts rest else alerts rest) else alerts rest
-- <<< GAP s1

-- >>> GAP s2 (checkpoint): no false alarm, and no missed alarm
def spec (f : List Nat → List Nat) : Prop :=
  ∀ xs : List Nat, (∀ x ∈ f xs, 100 < x ∧ x < 1000 * 1000) ∧ (∀ x ∈ xs, 100 < x → x < 1000 * 1000 → x ∈ f xs)
-- <<< GAP s2

-- >>> GAP helpers (optional): your own lemmas; you may leave this region empty
-- <<< GAP helpers

theorem spec_ref : spec alerts := by
  -- >>> GAP g1 (checkpoint): prove your statement for your `alerts`
  intro xs
  induction xs with
  | nil => simp [alerts]
  | cons y ys ih =>
    obtain ⟨h1, h2⟩ := ih
    by_cases hy : 100 < y
    · by_cases hz : y < 1000 * 1000
      · simp [alerts, hy, hz]
        exact ⟨h1, fun x hx hlt hlt2 => Or.inr (h2 x hx hlt hlt2)⟩
      · simp [alerts, hy, hz]
        exact ⟨h1, h2⟩
    · simp [alerts, hy]
      exact ⟨h1, h2⟩
  -- <<< GAP g1

/-- A log whose hottest reading is at most 100 raises no alert. -/
theorem alerts_quiet (xs : List Nat) (h : peak xs ≤ 100) : alerts xs = [] := by
  -- >>> GAP g2 (checkpoint): prove it for your `alerts`
  induction xs with
  | nil => rfl
  | cons y ys ih =>
    have hboth : y ≤ 100 ∧ peak ys ≤ 100 := by
      unfold peak at h
      by_cases hc : peak ys < y
      · simp [hc] at h
        omega
      · simp [hc] at h
        omega
    have hy : ¬ 100 < y := by omega
    simp [alerts, hy]
    exact ih hboth.2
  -- <<< GAP g2

end Alerts
