-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
/-!
# UniqueValues
Core (code) for lesson 12-01. A report wants each value of a list once, in increasing order: the
input `sample`, `[3, 1, 2, 1]`, should give `sampleAnswer`, `[1, 2, 3]`. You write the statement
`UniqueSortsTo xs ys`. The locked theorems test it: it must hold for the right answer and fail for
each wrong answer below. The file says nothing about any function that computes such a list.
-/
namespace UniqueValues

/-- The running input of the chapter. -/
def sample : List Nat := [3, 1, 2, 1]

/-- The output the report wants for `sample`: each value once, in increasing order. -/
def sampleAnswer : List Nat := [1, 2, 3]

-- >>> GAP s1 (core): ys lists each value of xs once, in increasing order, and nothing else.
def UniqueSortsTo (xs ys : List Nat) : Prop :=
  ys.Pairwise (· < ·) ∧ (∀ x ∈ xs, x ∈ ys) ∧ (∀ y ∈ ys, y ∈ xs)
-- <<< GAP s1

-- >>> GAP g1 (core): the right answer for the running input satisfies your statement.
theorem holds_ref : UniqueSortsTo sample sampleAnswer := by
  unfold UniqueSortsTo
  decide
-- <<< GAP g1

-- >>> GAP g2 (core): the honest insertion sort keeps the repeat; reject its output.
theorem kills_repeats : ¬ UniqueSortsTo sample [1, 1, 2, 3] := by
  unfold UniqueSortsTo
  decide
-- <<< GAP g2

-- >>> GAP g3 (core): reject an output with a value the input does not have.
theorem kills_extra : ¬ UniqueSortsTo sample [1, 2, 3, 4] := by
  unfold UniqueSortsTo
  decide
-- <<< GAP g3

-- >>> GAP g4 (core): reject the empty output.
theorem kills_empty : ¬ UniqueSortsTo sample [] := by
  unfold UniqueSortsTo
  decide
-- <<< GAP g4

-- >>> GAP g5 (core): reject the right values in the wrong order.
theorem kills_unsorted : ¬ UniqueSortsTo sample [3, 2, 1] := by
  unfold UniqueSortsTo
  decide
-- <<< GAP g5

-- >>> GAP g6 (core): for every n, a value repeated twice comes out once.
theorem holds_pair (n : Nat) : UniqueSortsTo [n, n] [n] := by
  unfold UniqueSortsTo
  simp
-- <<< GAP g6

-- >>> GAP g7 (core): for every n, the empty output is wrong for a one-element input.
theorem kills_single_empty (n : Nat) : ¬ UniqueSortsTo [n] [] := by
  unfold UniqueSortsTo
  simp
-- <<< GAP g7

-- >>> GAP g8 (core): reject an output that misses a value of the input.
theorem kills_missing : ¬ UniqueSortsTo sample [1, 3] := by
  unfold UniqueSortsTo
  decide
-- <<< GAP g8

-- >>> GAP g9 (core): for every n, an output that drops the larger of two values is wrong.
theorem kills_drop (n : Nat) : ¬ UniqueSortsTo [n, n + 1] [n] := by
  unfold UniqueSortsTo
  simp
-- <<< GAP g9

end UniqueValues
