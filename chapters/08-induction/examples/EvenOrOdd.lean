-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# EvenOrOdd
Every natural number is even or odd, proved by induction on the number. The step takes the
witness out of the induction hypothesis and picks the witness for the next number. Every step
carries its SAFE or CHOICE label for Proof Theater (lesson 08-02). The statement uses `2 * k`
and `2 * k + 1`; core Lean has no `Even` to lean on.
-/
namespace EvenOrOdd

/-- Every number is twice some `k`, or one more than twice some `k`. In the step, which `k`
works for `m + 1`, and where does it come from? -/
theorem even_or_odd (n : Nat) : ∃ k, n = 2 * k ∨ n = 2 * k + 1 := by
  induction n with -- @at e1 -- @safe
  | zero =>
    exists 0 -- @at e2 -- @choice
  | succ m ih =>
    obtain ⟨k, hk | hk⟩ := ih -- @at e3 -- @safe
    · exists k -- @at e4 -- @choice
      right -- @at e5 -- @choice
      omega -- @at e6 -- @safe
    · exists k + 1 -- @at e7 -- @choice
      left -- @at e8 -- @choice
      omega -- @at e9 -- @safe

end EvenOrOdd
