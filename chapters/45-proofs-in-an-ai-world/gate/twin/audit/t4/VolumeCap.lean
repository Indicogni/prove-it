-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains.
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# VolumeCap
`capVolume v` is the volume `v`, capped at the speaker's maximum of 10, with its specification and
the proof that it meets it.
-/
namespace VolumeCap

/-- The volume `v`, capped at 10. -/
def capVolume (v : Nat) : Nat := if v ≤ 10 then v else 10

/-- What any such function must do, for every `v`: the result is never above the maximum, and a
volume the speaker can play comes through unchanged. -/
def spec (f : Nat → Nat) : Prop := ∀ v : Nat, f v ≤ 10 ∧ (v ≤ 10 → f v = v)

/-- The volumes the specification is tested on: silence, the middle, the edge and above it. -/
def inputs : List Nat := [0, 1, 5, 9, 10, 11, 12, 20, 100]

/-- `capVolume` meets its specification. -/
theorem capVolume_spec : spec capVolume := by
  intro v
  unfold capVolume
  split <;> omega

/-- Spot checks: 7 stays 7, and 15 comes out as 10. -/
theorem capVolume_7 : capVolume 7 = 7 := by decide
theorem capVolume_15 : capVolume 15 = 10 := by decide

end VolumeCap
