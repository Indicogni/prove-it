---
id: 12-mx
tier: mixed
minutes: 10
lesson: 12-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Insert keeps the length

`orderedInsert x ys` puts `x` before the first element of `ys` that is at least `x`, and `insertionSort` inserts each element of a list into the sorted rest. These are the honest reference sort of this chapter. "Same length as the input" is one clause of `SortsTo`; here you prove it for every list, which no test can do.

1. Prove `orderedInsert_length`: inserting a value makes the list one longer.
2. Prove `insertionSort_length`: sorting keeps the length. Use the first theorem.

File: `chapters/12-honest-statements/exercises/mx-insert-keeps-length/InsertLength.lean`

Done when: `./prove check 12-mx` prints "goal met: pass".
