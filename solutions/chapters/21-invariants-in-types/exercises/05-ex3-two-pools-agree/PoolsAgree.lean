-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PoolsAgree
Stretch 21-05-ex3. The edge service's database pool, written twice: inside the type (`Pool cap`,
whose values carry the proof `fits`) and beside it (plain counts). You prove that the two versions
agree: run either one on the same count and you get the same count back. Nothing here says that
either version matches the pool the service really runs.
-/
namespace PoolsAgree

/-- The pool inside the type: room for `cap` connections, `inUse` handed out, and the proof
`fits` that there are at most `cap`. It models the count only. -/
structure Pool (cap : Nat) where
  inUse : Nat
  fits : inUse ≤ cap

/-- Inside: hand out one more connection, if there is room. -/
def Pool.acquire {cap : Nat} (p : Pool cap) : Option (Pool cap) :=
  if h : p.inUse < cap then some ⟨p.inUse + 1, h⟩ else none

/-- Inside: take back one connection. -/
def Pool.release {cap : Nat} (p : Pool cap) : Pool cap :=
  ⟨p.inUse - 1, by have hp := p.fits; omega⟩

/-- Beside: hand out one more connection, if fewer than `cap` are in use. -/
def acquire (cap inUse : Nat) : Option Nat :=
  if inUse < cap then some (inUse + 1) else none

/-- Beside: take back one connection. -/
def release (inUse : Nat) : Nat := inUse - 1

-- >>> GAP helpers (stretch): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- Acquiring inside the type and then reading the count gives what `acquire` gives on the count:
both succeed together, with the same new count, or both return `none`. `Option.map f` applies `f`
under a `some` and leaves `none` alone. -/
theorem acquire_agrees {cap : Nat} (p : Pool cap) :
    (p.acquire).map (·.inUse) = acquire cap p.inUse := by
  -- >>> GAP g1 (stretch): open both definitions, then one case per outcome of the check.
  unfold Pool.acquire acquire
  split <;> simp_all
  -- <<< GAP g1

/-- Releasing inside the type gives the count `release` gives. -/
theorem release_agrees {cap : Nat} (p : Pool cap) : (p.release).inUse = release p.inUse := by
  -- >>> GAP g2 (stretch): both sides compute to the same number.
  rfl
  -- <<< GAP g2

/-- The bound beside the type, for a count that comes from a pool: whatever `acquire` hands back
fits. Here it follows from `acquire_agrees` and the proof every pool carries. -/
theorem acquire_fits_of_pool {cap : Nat} (p : Pool cap) (next : Nat)
    (h : acquire cap p.inUse = some next) : next ≤ cap := by
  -- >>> GAP g3 (stretch): turn `h` into a statement about `p.acquire`, then use the new pool's proof.
  rw [← acquire_agrees] at h
  simp at h
  obtain ⟨q, _, rfl⟩ := h
  exact q.fits
  -- <<< GAP g3

/-- Witness: `acquire_fits_of_pool` on a real pool of three with two in use. -/
theorem acquire_fits_of_pool_witness : (3 : Nat) ≤ 3 :=
  acquire_fits_of_pool (⟨2, by decide⟩ : Pool 3) 3 rfl

end PoolsAgree
