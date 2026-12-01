<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-05-ex1 · model answer

`insert_sorted` proves that inserting any `x` into a sorted list gives a sorted list, by induction on the proof that the list is sorted: one case per rule of `Sorted`. In the case `nil` the result is `[x]`, sorted by `single`. In the case `single` the `if` of `insert` decides the order: `[x, y]` when `x ≤ y`, sorted by `cons` with the hypothesis `split` added, and `[y, x]` otherwise, sorted by `cons` with `y ≤ x`, which `omega` derives from `¬x ≤ y`. Without `h`, the theorem is false: inserting `2` into the unsorted `[3, 1]` gives `[2, 3, 1]`. The proof says nothing about whether `insert` keeps the elements of the list.
