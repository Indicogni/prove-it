-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# KillFails
A statement about sorts, checked on four sample lists: the output is sorted and has the input's
length. The theorem below claims that this statement rejects `zeroSort`. Does the proof go
through? If not, what does that say about the statement?
-/
namespace KillFails

/-- `ys` is sorted: every element is at most every element after it. -/
def Sorted (ys : List Nat) : Prop := ys.Pairwise (· ≤ ·)

/-- As many zeros as `xs` has elements. -/
def zeroSort (xs : List Nat) : List Nat := List.replicate xs.length 0

/-- The sample inputs. -/
def samples : List (List Nat) := [[], [1], [3, 1, 2, 1], [2, 2, 1]]

theorem kill_zeroSort :
    ¬ ∀ xs ∈ samples, Sorted (zeroSort xs) ∧ (zeroSort xs).length = xs.length := by
  unfold Sorted
  decide

end KillFails
