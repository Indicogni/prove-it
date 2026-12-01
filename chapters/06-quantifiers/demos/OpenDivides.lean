-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# OpenDivides
On `Nat`, `a ∣ b` is defined as an `∃`: "there is a `c` with `b = a * c`". So `obtain` can open
a divisibility hypothesis. What does the state show after it, at `s1`?
-/
namespace OpenDivides

theorem divides_unpacked (a b : Nat) (h : a ∣ b) : ∃ c, b = a * c := by
  obtain ⟨c, hc⟩ := h -- @at s1 -- @safe
  exact ⟨c, hc⟩ -- @at s2 -- @safe

end OpenDivides
