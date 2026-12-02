-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# NamedPool
Read-the-state item 21-05-st. The edge service's database pool once more, with its capacity in its
type. A teammate started the proof with `rw [h] at pool` (anchor `r1`) and stopped. Read the state
after that line, answer the questions in `ANSWERS.toml`, then finish the proof. Nothing here models
real connections.
-/
namespace NamedPool

/-- The edge service's pool of database connections, with room for `cap` of them; `fits` is the
proof that at most `cap` are in use. It models the count only. -/
structure Pool (cap : Nat) where
  inUse : Nat
  fits : inUse ≤ cap

/-- With a capacity of 3, at most 3 connections are in use. After `rw [h] at pool`, which pool does
the goal talk about, and what can you call it? -/
theorem inUse_le_three (cap : Nat) (pool : Pool cap) (h : cap = 3) : pool.inUse ≤ 3 := by
  rw [h] at pool -- @at r1
  -- >>> GAP g1 (read-state): give the pool the goal mentions a name, then finish with its proof.
  rename_i old
  subst h
  exact old.fits
  -- <<< GAP g1

/-- Witness: `inUse_le_three` on a real pool of three with two in use. -/
theorem inUse_le_three_witness : (⟨2, by decide⟩ : Pool 3).inUse ≤ 3 :=
  inUse_le_three 3 ⟨2, by decide⟩ rfl

end NamedPool
