-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import StockLib
/-!
# StockClient
Gate 42: the warehouse team's client theorems about the stock library `StockLib`. They were
proved against version 1. `./prove check --gate 42` runs this file against version 2, the current
release, and against version 3, the release candidate; every proof must pass against both. Each
GAP region has, in a comment above it, the proof that passed against version 1. The file says
nothing about prices, several products or moves that happen at the same time.
-/
namespace StockClient

open StockLib

/-- Reserving more leaves less available. -/
theorem reserve_more_leaves_less (s : Stock) (a b : Nat) (h : a ≤ b) :
    (s.reserve b).available ≤ (s.reserve a).available := by
  -- The version-1 proof was:
  --   simp
  --   omega
  -- >>> GAP g1 (gate): a proof that passes against version 2 and version 3.
  simp only [Stock.available_reserve]
  omega
  -- <<< GAP g1

/-- Two shipments that the reservations cover leave what is available unchanged. -/
theorem two_shipments (s : Stock) (a b : Nat) (h : a + b ≤ s.reserved) :
    ((s.ship a).ship b).available = s.available := by
  -- The version-1 proof was:
  --   rw [Stock.ship_ship, Stock.available_ship _ _ h]
  -- >>> GAP g2 (gate): a proof that passes against version 2 and version 3.
  rw [Stock.ship_add, Stock.available_ship _ _ h]
  -- <<< GAP g2

/-- No move leaves a reserved unit that is not on the shelf. -/
theorem covered_apply (m : Move) (s : Stock) (h : s.Covered) : (apply m s).Covered := by
  -- The version-1 proof was:
  --   cases m
  --   · simp only [apply, Stock.receive, Stock.Covered] at h ⊢
  --     omega
  --   · simp only [apply, Stock.reserve, Stock.Covered] at h ⊢
  --     omega
  --   · simp only [apply, Stock.ship, Stock.Covered] at h ⊢
  --     omega
  -- >>> GAP g3 (gate): a proof that passes against version 2 and version 3.
  cases m
  · simp only [apply, Stock.receive, Stock.Covered] at h ⊢
    omega
  · simp only [apply, Stock.reserve, Stock.Covered] at h ⊢
    omega
  · simp only [apply, Stock.release, Stock.Covered] at h ⊢
    omega
  · simp only [apply, Stock.ship, Stock.Covered] at h ⊢
    omega
  -- <<< GAP g3

/-- No list of moves leaves a reserved unit that is not on the shelf. -/
theorem covered_replay (ms : List Move) (s : Stock) (h : s.Covered) : (replay ms s).Covered := by
  -- The version-1 proof was:
  --   induction ms generalizing s with
  --   | nil => exact h
  --   | cons m ms ih => exact ih _ (covered_apply m s h)
  -- >>> GAP g4 (gate): a proof that passes against version 2 and version 3.
  induction ms generalizing s with
  | nil => exact h
  | cons m ms ih => exact ih _ (covered_apply m s h)
  -- <<< GAP g4

/-- Units received and then shipped leave the shelf as it was. -/
theorem receive_then_ship (s : Stock) (n : Nat) : ((s.receive n).ship n).onHand = s.onHand := by
  -- The version-1 proof was:
  --   simp
  -- >>> GAP g5 (gate): a proof that passes against version 2 and version 3.
  simp only [Stock.onHand_ship, Stock.onHand_receive]
  omega
  -- <<< GAP g5

end StockClient
