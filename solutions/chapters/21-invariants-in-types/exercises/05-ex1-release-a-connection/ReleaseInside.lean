-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ReleaseInside
Warm-up 21-05-ex1. The edge service's database pool keeps "at most `cap` connections in use" inside
its type. You write `Pool.release`, which takes one connection back, and so you owe the proof that
the new pool still fits. Nothing here models which connection comes back or who held it.
-/
namespace ReleaseInside

/-- The edge service's pool of database connections, with room for `cap` of them. `inUse` counts
the connections handed out, and `fits` is the proof that there are at most `cap`. It models the
count only. -/
structure Pool (cap : Nat) where
  inUse : Nat
  fits : inUse ≤ cap

/-- The empty pool, with no connection in use: the default value of every `Pool cap`. -/
instance {cap : Nat} : Inhabited (Pool cap) := ⟨⟨0, Nat.zero_le cap⟩⟩

/-- Take back one connection. Beside the type, a teammate wrote it on plain numbers as
`def release (inUse : Nat) : Nat := inUse - 1`, with a separate theorem that the result fits when
the old count fitted. Inside the type, the new pool must carry that proof itself: build it with
the count one lower (an empty pool stays empty, as `0 - 1 = 0` on `Nat`) and a proof that this
count is at most `cap`. -/
-- >>> GAP s1 (warm-up): a pool with one connection fewer in use, and the proof that it fits.
def Pool.release {cap : Nat} (p : Pool cap) : Pool cap :=
  ⟨p.inUse - 1, by
    have hp := p.fits
    omega⟩
-- <<< GAP s1

/-- Releasing from three in use leaves two. -/
theorem kills_three : Pool.release (⟨3, by decide⟩ : Pool 3) = ⟨2, by decide⟩ := by
  -- >>> GAP g1 (warm-up): both sides compute to the same pool.
  rfl
  -- <<< GAP g1

/-- Releasing from an empty pool leaves it empty. -/
theorem kills_zero : Pool.release (⟨0, by decide⟩ : Pool 3) = ⟨0, by decide⟩ := by
  -- >>> GAP g2 (warm-up): both sides compute to the same pool.
  rfl
  -- <<< GAP g2

/-- In a pool of ten, releasing from seven in use leaves six. -/
theorem kills_seven : Pool.release (⟨7, by decide⟩ : Pool 10) = ⟨6, by decide⟩ := by
  -- >>> GAP g3 (warm-up): both sides compute to the same pool.
  rfl
  -- <<< GAP g3

/-- In a pool of ten, releasing the last connection in use leaves none. -/
theorem kills_one : Pool.release (⟨1, by decide⟩ : Pool 10) = ⟨0, by decide⟩ := by
  -- >>> GAP g4 (warm-up): both sides compute to the same pool.
  rfl
  -- <<< GAP g4

end ReleaseInside
