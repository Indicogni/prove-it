-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# SensorPercent
Rep 16: `bv_decide` finds the bug. A sensor reports a 12-bit reading, 0 to 4095, and the firmware
shows it as a percentage with 16-bit arithmetic. A larger reading should never show a smaller
percentage. It does: `bv_decide` finds a pair of readings that breaks it, and you pin that pair as
a theorem.
-/
namespace SensorPercent

/-- The percentage shown for a raw reading, computed at 16 bits. -/
def toPercent (raw : UInt16) : UInt16 := raw * 100 / 4095

/-- Two readings within the sensor's range, the larger one shown as a smaller percentage. -/
theorem toPercent_not_monotone :
    ∃ a b : UInt16, a ≤ b ∧ b ≤ 4095 ∧ toPercent b < toPercent a := by
  -- >>> GAP g1 (rep): the pair that `bv_decide` reported, checked by `decide`.
  exact ⟨727, 2007, by decide⟩
  -- <<< GAP g1

end SensorPercent
