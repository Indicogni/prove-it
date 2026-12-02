-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AsBigAsEach
Core exercise (math lens) for lesson 06-05. Three statements of the shape "for each …, there
is …", where the witness may depend on the names chosen before it: one about members of a list,
one about multiples, one about a threshold. Then the threshold statement with its `∃ N` moved in
front of `∀ k`, which is false: you prove its negation. `a ∣ b` is read "a divides b" and typed
`\mid`.
-/
namespace AsBigAsEach

/-- In every list of numbers, each member has a member at least as big as it. The lists are
arbitrary now, so `decide` cannot settle this. -/
theorem each_has_bigger_member : ∀ xs : List Nat, ∀ x ∈ xs, ∃ m ∈ xs, x ≤ m := by
  intro xs x hx
  -- >>> GAP g1 (core): give a member of xs, the proof that it is a member, and the inequality.
  exact ⟨x, hx, Nat.le_refl x⟩
  -- <<< GAP g1

/-- Every number has a multiple at least as large as itself. -/
theorem has_multiple_at_least : ∀ a : Nat, ∃ b : Nat, a ∣ b ∧ a ≤ b := by
  intro a
  -- >>> GAP g2 (core): give a multiple of a that depends on a, then the two proofs.
  exact ⟨a, Nat.dvd_refl a, Nat.le_refl a⟩
  -- <<< GAP g2

/-- For every bound `k`, from some point on every number is at least `k`: the shape of
"`n` tends to infinity". The threshold `N` is chosen after `k`, so it may depend on it. -/
theorem eventually_at_least : ∀ k : Nat, ∃ N : Nat, ∀ n : Nat, N ≤ n → k ≤ n := by
  intro k
  -- >>> GAP g3 (core): give a threshold that depends on k, then a function that handles every n.
  exact ⟨k, fun n hn => hn⟩
  -- <<< GAP g3

/-- The same body with `∃ N` moved in front of `∀ k`: one threshold after which every number is
at least every bound. It is false, so you prove its negation. -/
theorem no_threshold_for_every_bound :
    ¬ ∃ N : Nat, ∀ k : Nat, ∀ n : Nat, N ≤ n → k ≤ n := by
  -- >>> GAP g4 (core): open the box, then use the promise at a bound and a number that break it.
  rintro ⟨N, hN⟩
  exact Nat.lt_irrefl N (hN (N + 1) N (Nat.le_refl N))
  -- <<< GAP g4

end AsBigAsEach
