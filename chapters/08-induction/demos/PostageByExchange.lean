-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# PostageByExchange
The postage claim of lesson 08-05 by ordinary induction, for the `:::deeper` fold. The step
from `k` to `k + 1` cannot ask about `k - 2`; it trades stamps instead: one 5 for two 3s, or,
when there is no 5, three 3s for two 5s. It proves the same statement as `examples/Postage.lean`
with a less uniform step.
-/
namespace PostageByExchange

/-- From 8 on, every amount is `a` stamps of 3 plus `b` stamps of 5. -/
theorem postage (n : Nat) (h : 8 ≤ n) : ∃ a b, n = 3 * a + 5 * b := by
  induction n with
  | zero => omega
  | succ k ih =>
    by_cases hk : k < 8
    · exact ⟨1, 1, by omega⟩
    · obtain ⟨p, q, hpq⟩ := ih (by omega)
      by_cases hq : 1 ≤ q
      · exact ⟨p + 2, q - 1, by omega⟩
      · exact ⟨p - 3, q + 2, by omega⟩

end PostageByExchange
