---
id: 10-05-ex3
tier: stretch
minutes: 20
lesson: 10-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Sorting keeps every element

This is the chapter's Stretch, off the clock. It finishes the permutation half of insertion sort's specification, which lesson 09-05 showed in a preview. Lesson 09-05 is on the core paths; on the Essentials path this item is optional, and the file supplies everything it needs.

`insert x xs` walks along `xs` and puts `x` in front of the first element that is at least `x`. `insertionSort` inserts each element into the sorted rest. Lesson 09-05 proves that the result is sorted. Sorted is half of the specification of 09-02: the always-empty "sort" returns a sorted list too. The other half says that the output is a permutation of the input. `~` is read "is a permutation of" and needs `open List` (lesson 09-02); the file opens it for you.

1. Prove `insert_perm`: inserting `x` into `xs` gives a rearrangement of `x :: xs`. Work by induction on `xs`. In the step, `insert` asks whether `x ≤ y`, so split on that with `by_cases`. In each branch, let `simp` unfold `insert` with the case hypothesis, and read what is left: in one branch nothing, in the other a permutation you build from the induction hypothesis and the permutation facts of lesson 10-05 (`List.Perm.cons`, `List.Perm.trans`, `List.Perm.swap`).
2. Prove `sort_perm` by induction on `xs`, chaining `insert_perm` with the induction hypothesis.
3. In `chapters/10-automation/NOTES.md`, at the end of the section "10-05", write the permutation step of `insert_perm` in words: which two elements change places, and why that keeps every element.

File: `chapters/10-automation/exercises/05-ex3-sorting-keeps-every-element/InsertPerm.lean`

Done when: `./prove check 10-05-ex3` prints "goal met: pass".
