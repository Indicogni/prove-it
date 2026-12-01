<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-05-st · model answer

`cons_insert_sorted` proves the hard step of `insert_sorted`: when `x` is not at most `y`, putting `y` in front of a sorted `insert x (z :: rest)` keeps it sorted, provided `y ≤ z`. After `split` on the goal, `h` still holds its own `if`, because `split` without `at` changes the goal only; `split at h` in each case of the goal gives four pairings. In the two where the tests agree, `Sorted.cons` uses `h` directly, with `y ≤ x` from `hxy` by `omega` or `y ≤ z` from `hyz`; the other two hold `x ≤ z` and `¬x ≤ z` together, and `omega` closes them. Without `hxy` the case where `x` comes second fails: `y ≤ x` need not hold.
