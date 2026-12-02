-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
import Mathlib.Data.Set.Image
import Mathlib.Tactic.Common
/-!
# ShiftByThree
AI item 32-ai2. The team's claim: adding 3 is a bijection of the integers, so every id can be
shifted by 3 and shifted back with nothing lost and nothing left over. The file states the claim
for the map `fun n : ℤ => n + 3` only; it says nothing about how the ids are stored.
-/
namespace ShiftByThree

/-- The claim, as the team wrote it in the ticket: adding 3 is a bijection of `ℤ`, one-to-one and
onto. -/
-- >>> GAP g1 (ai): paste the assistant's theorem over this region, run the check, then fix.
theorem shift_bijective : Function.Bijective (fun n : ℤ => n + 3) := by
  constructor
  · intro a b h
    have h' : a + 3 = b + 3 := h
    omega
  · intro b
    exists b - 3
    change b - 3 + 3 = b
    omega
-- <<< GAP g1

end ShiftByThree
