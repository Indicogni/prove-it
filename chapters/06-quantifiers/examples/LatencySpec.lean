-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# LatencySpec
Lesson 06-06's code example. One load test sent three requests, numbered 0, 1 and 2, and logged
the cost of each in milliseconds. A spec says every request of the batch finished within
250 ms; the file refutes it. It models the logged numbers only: no clock, no network.
-/
namespace LatencySpec

/-- The logged cost, in milliseconds, of request `i` of the batch. Only `i < 3` names a request;
the value at other numbers means nothing. -/
def cost (i : Nat) : Nat := if i = 0 then 120 else if i = 1 then 80 else 300

/-- The spec's negation with `¬` moved in: some request of the batch took more than 250 ms.
Which one? -/
theorem slow_request : ∃ i : Nat, i < 3 ∧ ¬ cost i ≤ 250 := by
  exact ⟨2, by decide, by decide⟩ -- @at s1 -- @safe

/-- The spec "every request of the batch finished within 250 ms", refuted through the moved-in
form. -/
theorem spec_too_strong : ¬ ∀ i : Nat, i < 3 → cost i ≤ 250 := by
  intro h -- @at s2 -- @safe
  obtain ⟨i, hi, hslow⟩ := slow_request -- @at s3 -- @safe
  exact hslow (h i hi) -- @at s4 -- @safe

/-- The same statement once more. Only three values of `i` matter: can `decide` check it? -/
theorem spec_too_strong_decided : ¬ ∀ i : Nat, i < 3 → cost i ≤ 250 := by
  decide -- @at s5 -- @safe

end LatencySpec
