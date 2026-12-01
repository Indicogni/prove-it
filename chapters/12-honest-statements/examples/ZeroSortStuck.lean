-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# ZeroSortStuck
Read-the-state file for lesson 12-01. A teammate tries to prove that `zeroSort` sorts every list.
The proof splits `SortsTo` into its three clauses and handles them one bullet at a time; it
stops at a `sorry`. Read each goal: which one could no step ever close?
-/
namespace ZeroSortStuck

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- `ys` is `xs` sorted: `ys` is ascending, has the same length as `xs`, and holds each value of
`xs` exactly as often as `xs` does. -/
def SortsTo (xs ys : List Nat) : Prop :=
  Sorted ys ∧ ys.length = xs.length ∧ ∀ x ∈ xs, ys.count x = xs.count x

/-- As many zeros as `xs` has elements. -/
def zeroSort (xs : List Nat) : List Nat := List.replicate xs.length 0

theorem zeroSort_sortsTo (xs : List Nat) : SortsTo xs (zeroSort xs) := by
  unfold SortsTo Sorted zeroSort -- @at t1
  refine ⟨?_, ?_, ?_⟩ -- @at t2
  · simp -- @at t3
  · simp -- @at t4
  · intro x hx -- @at t5
    sorry -- @at t6

end ZeroSortStuck
