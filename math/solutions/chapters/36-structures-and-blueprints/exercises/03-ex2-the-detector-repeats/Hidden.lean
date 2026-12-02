-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace DetectorRepeats.Hidden
open DetectorRepeats

/-- Your `kernel_has_turn`, read back as the claim the README asks for. -/
-- @lesson 36-03
theorem kernel_has_turn_check : ∃ g, g ∈ isFlip.ker ∧ g ≠ 1 := by
  first
    | exact (let ⟨g, h1, h2⟩ := kernel_has_turn; ⟨g, h1, h2⟩)
    | exact kernel_has_turn

end DetectorRepeats.Hidden
