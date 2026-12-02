-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ShiftTraffic
Warm-up 21-04-ex1. During a canary release the edge service moves traffic from the stable version
to the canary in steps. You write the step, `Split.shift`, so that every split it returns still
carries its proof that the shares add up to 10000. Two locked evaluations test it. Nothing here
models when a step is taken or how the router applies it.
-/
namespace ShiftTraffic

/-- A traffic split between the stable and the canary version of the application, in basis points
(10000 is all of the traffic). `total` is a proof that the two shares add up to all of the traffic.
It leaves out how a router turns basis points into requests. -/
structure Split where
  stable : Nat
  canary : Nat
  total : stable + canary = 10000
  deriving Repr

/-- No release yet: all of the traffic goes to the stable version. -/
instance : Inhabited Split := ⟨⟨10000, 0, rfl⟩⟩

/-- One step of the release: move `d` basis points from the stable version to the canary when the
stable version has at least `d`, and leave the split unchanged otherwise. The new value needs its
own `total`: which facts does its proof need, and where do they come from? -/
-- >>> GAP s1 (warm-up): move `d` from stable to canary when stable has `d`; otherwise return `s`.
def Split.shift (s : Split) (d : Nat) : Split :=
  if h : d ≤ s.stable then
    { stable := s.stable - d, canary := s.canary + d, total := by have := s.total; omega }
  else s
-- <<< GAP s1

/-- A step of 100 basis points from a split of 9500 and 500. -/
theorem shift_moves : Split.shift ⟨9500, 500, rfl⟩ 100 = ⟨9400, 600, rfl⟩ := by
  -- >>> GAP g1 (warm-up): both sides compute to the same split.
  rfl
  -- <<< GAP g1

/-- A step of 200 when the stable version has only 100 left changes nothing. -/
theorem shift_refuses : Split.shift ⟨100, 9900, rfl⟩ 200 = ⟨100, 9900, rfl⟩ := by
  -- >>> GAP g2 (warm-up): both sides compute to the same split.
  rfl
  -- <<< GAP g2

/-- A step of exactly what the stable version has left moves all of it. -/
theorem shift_all : Split.shift ⟨100, 9900, rfl⟩ 100 = ⟨0, 10000, rfl⟩ := by
  -- >>> GAP g3 (warm-up): both sides compute to the same split.
  rfl
  -- <<< GAP g3

/-- A step of 200 when the stable version has only 50 left changes nothing. -/
theorem shift_refuses_low : Split.shift ⟨50, 9950, rfl⟩ 200 = ⟨50, 9950, rfl⟩ := by
  -- >>> GAP g4 (warm-up): both sides compute to the same split.
  rfl
  -- <<< GAP g4

/-- A large step, 9000 basis points at once, from a split with no release yet. -/
theorem shift_large : Split.shift ⟨10000, 0, rfl⟩ 9000 = ⟨1000, 9000, rfl⟩ := by
  -- >>> GAP g5 (warm-up): both sides compute to the same split.
  rfl
  -- <<< GAP g5

end ShiftTraffic
