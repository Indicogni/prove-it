<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 12-mx · Model answer

`orderedInsert_length` is proved by induction on the list: for the empty list, inserting gives a one-element list, which `rfl` checks by computation; for `y :: ys`, `by_cases h : x ≤ y` follows the `if` in the definition. When `x ≤ y`, `x` goes in front and `simp [orderedInsert, h]` finishes; otherwise `x` goes into the tail, and the induction hypothesis `ih` gives the tail's new length. `insertionSort_length` follows by a second induction, using `orderedInsert_length` at each step. Together they prove the length clause of `SortsTo` for every list, which a test on a few lists cannot. They say nothing about sortedness or about the counts of each value; those are the other two clauses.
