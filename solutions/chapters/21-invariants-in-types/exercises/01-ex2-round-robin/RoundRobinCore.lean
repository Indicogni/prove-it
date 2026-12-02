-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# RoundRobinCore
Core 21-01-ex2. The edge service spreads requests over its backends in turn: request number `n`
goes to backend `n % backends.size`. You prove three facts about `pick`: an empty pool answers
`none`, a pool with a backend always answers, and the second round repeats the first. Nothing here
models health checks, weights or retries.
-/
namespace RoundRobinCore

/-- Round robin over the backend pool: request number `n` goes to backend `n % backends.size`, so
requests go round the pool in turn; with no backend there is nowhere to send it. The read carries
its proof, `Nat.mod_lt n h`, in place. It models the choice of backend only. -/
def pick (backends : Array String) (n : Nat) : Option String :=
  if h : 0 < backends.size then some (backends[n % backends.size]'(Nat.mod_lt n h)) else none

-- >>> GAP helpers (core): lemmas of your own, if you want them.
-- <<< GAP helpers

/-- An empty pool never answers. -/
theorem pick_empty (n : Nat) : pick #[] n = none := by
  -- >>> GAP g1 (core): the check fails for the empty pool.
  rfl
  -- <<< GAP g1

/-- A pool with at least one backend always answers. -/
theorem pick_some (backends : Array String) (n : Nat) (h : 0 < backends.size) :
    ∃ b, pick backends n = some b := by
  -- >>> GAP g2 (core): the check succeeds, so the answer is `some` of the read.
  unfold pick
  simp [h]
  -- <<< GAP g2

/-- Request `n + backends.size` goes where request `n` went in the first round. -/
theorem pick_second_round (backends : Array String) (n : Nat) (h : n < backends.size) :
    pick backends (n + backends.size) = some backends[n] := by
  -- >>> GAP g3 (core): remove the `if`, then simplify the index inside the read.
  unfold pick
  have hpos : 0 < backends.size := by omega
  simp [hpos, Nat.mod_eq_of_lt h]
  -- <<< GAP g3

/-- Witness: `pick_second_round` on a real pool of two backends, for request 1 + 2. -/
theorem pick_second_round_witness : pick #["a", "b"] (1 + 2) = some "b" :=
  pick_second_round #["a", "b"] 1 (by decide)

end RoundRobinCore
