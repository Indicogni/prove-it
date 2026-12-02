-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# WrapRefutes
Lesson 23-01: one more than 255, compared with 255, at type `UInt8`. `decide` evaluates the
claim. Does it prove it, refute it, or fail for another reason?
-/
namespace WrapRefutes

theorem succ_gt : (255 : UInt8) + 1 > 255 := by
  decide

end WrapRefutes
