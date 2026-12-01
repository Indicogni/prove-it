-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Timeouts
Lesson 06-05's code example. A request is modelled by its cost `r` in milliseconds and a timeout
by a number `t`. Three statements: a timeout for each request, one timeout for every possible
request, and one timeout for a fixed batch. The file models numbers only: no clock, no network,
no scheduler.
-/
namespace Timeouts

/-- For every request there is a timeout at least as large as its cost. When you choose `t`,
is `r` already known? -/
theorem per_request : ∀ r : Nat, ∃ t : Nat, r ≤ t := by
  intro r -- @at s1 -- @safe
  exact ⟨r, Nat.le_refl r⟩ -- @at s2 -- @safe

/-- One timeout `t` that covers every possible cost: `r ≤ t` for every `r`. Which request breaks
the promise of a given `t`? -/
theorem one_for_all_fails : ¬ ∃ t : Nat, ∀ r : Nat, r ≤ t := by
  rintro ⟨t, ht⟩ -- @at s3 -- @safe
  exact Nat.lt_irrefl t (ht (t + 1)) -- @at s4 -- @safe

/-- A fixed batch of three requests does have one timeout for all of them. Why does the order
`∃ t, ∀ r` work here and fail in `one_for_all_fails`? -/
theorem batch_has_one : ∃ t : Nat, ∀ r ∈ [120, 80, 300], r ≤ t := by
  exact ⟨300, by decide⟩ -- @at s5 -- @safe

end Timeouts
