-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# AuditFixesTwin
Gate 45 twin, part B: two pieces of work that only you can do. Neither says how any package of
part A should be judged; that is the audit's job.

1. `evenDown` rounds a number down to an even number. You write `spec`, the statement any such
   function should meet, and prove it for `evenDown`. Your statement is graded by the wrong
   versions of `evenDown` it rejects.
2. An even number and an odd number are never equal. You prove that the hypothesis saying so
   clashes.
-/
namespace AuditFixesTwin

/-- Supplied: the largest even number that is at most `n`. -/
def evenDown (n : Nat) : Nat := n - n % 2

-- >>> GAP helpers (optional): your own definitions and lemmas
-- <<< GAP helpers

/-! ## 1. A statement for rounding down to an even number -/

-- >>> GAP s1 (gate): what any correct `evenDown` must do, for every `n`
def spec (f : Nat → Nat) : Prop :=
  ∀ n : Nat, 2 ∣ f n ∧ f n ≤ n ∧ ∀ q, q ≤ n → 2 ∣ q → q ≤ f n
-- <<< GAP s1

theorem spec_ref : spec evenDown := by
  -- >>> GAP g1 (gate): prove your statement for `evenDown`
  intro n
  refine ⟨?_, ?_, ?_⟩
  · unfold evenDown
    omega
  · unfold evenDown
    omega
  · intro q hq h2
    unfold evenDown
    omega
  -- <<< GAP g1

/-! ## 2. Even is never odd -/

/-- Twice `a` is even and one more than twice `b` is odd, so the two are never equal. -/
theorem even_odd_clash (a b : Nat) (h : 2 * a = 2 * b + 1) : False := by
  -- >>> GAP g2 (gate): no `a` and `b` satisfy it
  omega
  -- <<< GAP g2

end AuditFixesTwin
