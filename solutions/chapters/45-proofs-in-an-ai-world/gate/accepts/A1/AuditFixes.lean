-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AuditFixes
Gate 45, part B: two pieces of work that only you can do. Neither says how any package of part A
should be judged; that is the audit's job.

1. `roundUp` rounds an order up to a whole number of packs of 3. You write `spec`, the statement
   any such function should meet, and prove it for `roundUp`. Your statement is graded by the
   wrong versions of `roundUp` it rejects.
2. Two hypotheses about a number and its remainder can never both hold. You prove that they clash.
-/
namespace AuditFixes

/-- Supplied: the smallest multiple of 3 that is at least `n`. -/
def roundUp (n : Nat) : Nat := n + (3 - n % 3) % 3

-- >>> GAP helpers (optional): your own definitions and lemmas
-- <<< GAP helpers

/-! ## 1. A statement for rounding up to a multiple of 3 -/

-- >>> GAP s1 (gate): what any correct `roundUp` must do, for every `n`
def spec (f : Nat → Nat) : Prop :=
  ∀ n : Nat, 3 ∣ f n ∧ n ≤ f n ∧ ∀ q < f n, 3 ∣ q → q < n
-- <<< GAP s1

theorem spec_ref : spec roundUp := by
  -- >>> GAP g1 (gate): prove your statement for `roundUp`
  intro n
  refine ⟨?_, ?_, ?_⟩
  · unfold roundUp
    omega
  · unfold roundUp
    omega
  · intro q hq h3
    unfold roundUp at hq
    omega
  -- <<< GAP g1

/-! ## 2. Two hypotheses that clash -/

/-- `n` is three times `k`, and `n` leaves remainder 1 when divided by 3: the two cannot both hold. -/
theorem triple_rem_clash (n k : Nat) (hk : n = 3 * k) (hr : n % 3 = 1) : False := by
  -- >>> GAP g2 (gate): no `n` and `k` satisfy both
  omega
  -- <<< GAP g2

end AuditFixes
