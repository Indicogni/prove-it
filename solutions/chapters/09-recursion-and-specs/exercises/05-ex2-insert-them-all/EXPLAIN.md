<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 09-05-ex2 · model answer

`insertAll_sorted` proves that inserting the elements of any list `xs`, one at a time, into a sorted `ys` gives a sorted list; with `ys = []` that makes `insertAll` a sort whose output is always in order. The induction is on `xs`, `generalizing ys`, because the recursive call passes `insert x ys` instead of `ys`: the induction hypothesis must hold for every sorted accumulator, and `insert_sorted` supplies the proof that `insert x ys` is one. Drop the hypothesis `h` and the claim fails at once: `insertAll [] [2, 1]` is `[2, 1]`. Like `insertionSort_sorted`, it says nothing about keeping the elements: the permutation half is still open.
