-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# FollowsN
Warm-up for lesson 06-05: statements of the shape `∀ n, ∃ m, …`, where the witness `m` is chosen
after `n` and may depend on it. The first theorem is worked for you; the other two are yours.
-/
namespace FollowsN

/-- Worked: every number is below the successor of some number. The witness is `n` itself. -/
theorem below_successor_of : ∀ n : Nat, ∃ m : Nat, n < m + 1 := by
  intro n -- @safe
  exact ⟨n, Nat.lt_add_one n⟩ -- @safe

/-- For every `n` there is an `m` that is at least `n` and at most `n`. Which `m` is that? -/
theorem pinned_between : ∀ n : Nat, ∃ m : Nat, n ≤ m ∧ m ≤ n := by
  intro n
  -- >>> GAP g1 (warm-up): give the witness and both inequalities in one anonymous constructor.
  exact ⟨n, Nat.le_refl n, Nat.le_refl n⟩
  -- <<< GAP g1

/-- For every `n` there are two numbers above it in a row: `n < m` and `m < k`. The second
witness is chosen after the first. -/
theorem two_steps_above : ∀ n : Nat, ∃ m : Nat, ∃ k : Nat, n < m ∧ m < k := by
  intro n
  -- >>> GAP g2 (warm-up): give both witnesses, each in terms of the names already chosen, then the two proofs.
  exact ⟨n + 1, n + 1 + 1, Nat.lt_add_one n, Nat.lt_add_one (n + 1)⟩
  -- <<< GAP g2

end FollowsN
