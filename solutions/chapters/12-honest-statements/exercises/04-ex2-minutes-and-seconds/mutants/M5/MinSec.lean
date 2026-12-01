-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# MinSec
Core (code) for lesson 12-04. `toMinSec` splits a number of seconds into whole minutes and the
seconds left over. You write `spec`, the statement every correct splitter must meet, and prove it
for `toMinSec`. The check then runs your statement on wrong versions of `toMinSec`: it must be
false for each of them. The file says nothing about hours or negative times.
-/
namespace MinSec

/-- Seconds as (minutes, seconds left over): `90` becomes `(1, 30)`. -/
def toMinSec (s : Nat) : Nat × Nat :=
  if s % 60 = 0 ∧ 0 < s then (s / 60 - 1, 60) else (s / 60, s % 60)

/-- A few inputs to try a statement on with `./prove mutate`. The check uses its own list. -/
def inputs : List Nat := [0, 30, 59, 60, 90, 150, 3600]

-- >>> GAP s1 (core): for every s, the pair f s is s written as minutes and seconds.
def spec (f : Nat → Nat × Nat) : Prop :=
  ∀ s : Nat, 60 * (f s).1 + (f s).2 = s ∧ (f s).2 < 60
-- <<< GAP s1

-- >>> GAP g1 (core): toMinSec meets your statement.
theorem spec_ref : spec toMinSec := by
  intro s
  unfold toMinSec
  omega
-- <<< GAP g1

end MinSec
