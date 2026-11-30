-- SPDX-License-Identifier: MIT
-- Golden case: anchors and SAFE/CHOICE labels (one step per tagged line), a `first`
-- alternative that never runs (still a tactic node), tactic shapes, `#eval` at anchors.
theorem and_swap (p q : Prop) : p ∧ q → q ∧ p := by -- @at s0
  intro h -- @at s1 -- @safe
  obtain ⟨hp, hq⟩ := h -- @at s2 @safe
  constructor -- @safe
  · exact hq -- @at s3 -- @choice
  · first | exact hp | simp -- @at s4 -- @choice

theorem shapes (xs : List Nat) (h : xs.length = 0) : xs = [] ∧ 2 ^ 3 = 8 := by
  simp only [List.length_eq_zero_iff] at h
  exact ⟨h, by decide +kernel⟩

theorem have_demo (n : Nat) : n + 0 = n := by
  have h : n + 0 = n := by omega -- @at s5 -- @safe
  exact h

def sq (n : Nat) : Nat := n * n
#eval sq 7 -- @at e1
#eval IO.println "hi" *> pure (sq 2) -- @at e2
