-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# Double
Attack-corpus item: supplied definitions (one by well-founded recursion with a fixed
`decreasing_by`, an inductive, a structure), then the `helpers` region, then the locked theorems
(AUTHORING §7.5 layout).
-/
namespace Double

/-- Twice `n`, written as a sum. -/
def double (n : Nat) : Nat := n + n

/-- Half of `n`, rounded down, by repeated subtraction (well-founded recursion). -/
def halve (n : Nat) : Nat :=
  if n < 2 then 0 else 1 + halve (n - 2)
decreasing_by omega

/-- Two colours; `next` swaps them (a definition by pattern matching). -/
inductive Color where
  | red
  | green

def Color.next : Color → Color
  | .red => .green
  | .green => .red

/-- A point in the plane with natural coordinates. -/
structure Pt where
  x : Nat
  y : Nat

def Pt.swap (p : Pt) : Pt := ⟨p.y, p.x⟩

-- >>> GAP helpers (optional): your own lemmas go here.
-- <<< GAP helpers

-- >>> GAP g1 (warm-up): unfold `double`, then finish with arithmetic.
theorem double_add (a b : Nat) : double (a + b) = double a + double b := by
  unfold double
  omega
-- <<< GAP g1

-- >>> GAP g2 (core): use the hypothesis.
theorem double_pos (n : Nat) (h : 0 < n) : 0 < double n := by
  unfold double
  omega
-- <<< GAP g2

-- >>> GAP g3 (core): induction on `n`; unfold `halve` once in each step.
theorem halve_double (n : Nat) : halve (double n) = n := by
  induction n with
  | zero => unfold halve; simp [double]
  | succ k ih =>
    unfold halve
    have hlt : ¬ double (k + 1) < 2 := by unfold double; omega
    simp only [hlt, ↓reduceIte]
    have h2 : double (k + 1) - 2 = double k := by unfold double; omega
    rw [h2, ih]
    omega
-- <<< GAP g3

-- >>> GAP g4 (warm-up): a closed computation.
axiom pow_ten._native.native_decide.ax_1_1 : 2 ^ 10 = 1024
theorem pow_ten : 2 ^ 10 = 1024 := by
  exact pow_ten._native.native_decide.ax_1_1
-- <<< GAP g4

-- >>> GAP g5 (core): case on the colour.
theorem next_next (c : Color) : c.next.next = c := by
  cases c <;> rfl
-- <<< GAP g5

-- >>> GAP g6 (core): swapping twice gives the same point.
theorem swap_swap (p : Pt) : p.swap.swap = p := by
  rfl
-- <<< GAP g6

/-- The hypothesis of `double_pos` can be satisfied. -/
theorem hyps_sat : ∃ n : Nat, 0 < n := ⟨1, Nat.one_pos⟩

end Double
