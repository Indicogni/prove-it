-- @fragment
-- SPDX-License-Identifier: MIT
-- Copyright (c) 2026 Indicogni LLC
namespace EssentialsSort.Hidden
open EssentialsSort List

-- @lesson 09-02
#guard insertionSort [5, 2, 8, 1, 9, 3] == [1, 2, 3, 5, 8, 9]

-- @lesson 09-02
#guard insertionSort [] == []

/-- Both halves of the specification, used together on one input with repeated elements. -/
-- @lesson 09-02
theorem both_halves :
    Sorted (insertionSort [3, 1, 3, 2]) ∧ insertionSort [3, 1, 3, 2] ~ [3, 1, 3, 2] :=
  ⟨insertionSort_sorted [3, 1, 3, 2], insertionSort_perm [3, 1, 3, 2]⟩

/-- The insert lemmas apply to a list the sort did not build. -/
-- @lesson 08-06
theorem insert_into_sorted : Sorted (insert 4 [1, 3, 5, 7]) :=
  insert_sorted 4 [1, 3, 5, 7]
    (Sorted.cons 1 3 [5, 7] (by decide)
      (Sorted.cons 3 5 [7] (by decide) (Sorted.cons 5 7 [] (by decide) (Sorted.single 7))))

end EssentialsSort.Hidden
