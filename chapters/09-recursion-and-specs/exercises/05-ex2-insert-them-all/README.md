---
id: 09-05-ex2
tier: core
minutes: 8
lesson: 09-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Insert them all

`insertionSort` sorts the tail, then inserts the head. `insertAll` works the other way round, the way a loop with an accumulator does: it carries a sorted list `ys` and inserts the elements of `xs` into it one at a time. Started with `ys = []`, it is a sort.

The file supplies `insert_sorted` and `insertionSort_sorted`, both proved, as the model.

1. `insertAll_sorted`: if `ys` is sorted, so is `insertAll xs ys`. Copy the shape of `insertionSort_sorted`: induction on `xs`, then `insert_sorted` in the second case. Read the hypothesis in that case before you use it: is it about the list you need? The recursive call of `insertAll` does not pass `ys`; it passes `insert x ys`.
2. `insertAll_nil_sorted`: the sort that starts from `[]` returns a sorted list. One line, from `insertAll_sorted`.

The file ends with a witness: `insertAll_sorted` with a sorted second list that is not empty, which `./prove check` proves once your proofs are done.

The file is `chapters/09-recursion-and-specs/exercises/05-ex2-insert-them-all/InsertAll.lean`. A math variant of the same skill is `09-05-ex2m`; do either.

Done when: `./prove check 09-05-ex2` prints "goal met: pass".
