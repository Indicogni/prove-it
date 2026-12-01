-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# DecideNeedsUnfold
`decide` checked `[1, 2, 2] = [1, 2, 2]` in earlier chapters. Here it is asked whether
`[1, 1, 2, 3]` is `[3, 1, 2, 1]` sorted, where `SortsTo` is a definition from this chapter. What
does Lean say, and which line does it underline?
-/
namespace DecideNeedsUnfold

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- `ys` is `xs` sorted: ascending, same length, and each value of `xs` as often as in `xs`. -/
def SortsTo (xs ys : List Nat) : Prop :=
  Sorted ys ∧ ys.length = xs.length ∧ ∀ x ∈ xs, ys.count x = xs.count x

theorem sample_sorts : SortsTo [3, 1, 2, 1] [1, 1, 2, 3] := by
  decide

end DecideNeedsUnfold
