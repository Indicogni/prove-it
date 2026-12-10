-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ClampContract
Lesson 43-05: the contract `InstanceHijack.lean` is checked against with `./prove ai-check`: the
clamp of chapter 00 and its upper bound, stated with the library's own `≤` on `Int`. The proof is
left as `sorry`; a contract fixes statements, not proofs.
-/
namespace ClampContract

/-- The clamp of chapter 00: below `lo` gives `lo`, above `hi` gives `hi`, otherwise `x`. -/
def clamp (lo hi x : Int) : Int :=
  if x < lo then lo else if hi < x then hi else x

/-- The clamp never exceeds the upper end, when the range is not empty. -/
theorem clamp_le_hi (lo hi x : Int) (h : lo ≤ hi) : clamp lo hi x ≤ hi := by
  sorry

end ClampContract
