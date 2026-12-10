---
id: 40-01-ex1
tier: warm-up
minutes: 5
lesson: 40-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Map keeps the length

`Vec.map f xs` applies `f` to every value of the vector `xs`. Its type, `Vec α n → Vec β n`, already says that the length does not change; these three theorems say what happens to the values. Each statement is locked, and each whole proof is yours.

1. `toList_map`: mapping a vector and then forgetting its length gives the list you get by forgetting first and mapping the list.
2. `map_map`: two maps in a row, first `f` and then `g`, are one map by the function that applies `f` and then `g`.
3. `map_id`: mapping the function that returns its input gives back the same vector.

Each proof is an induction on the vector. In the `cons` case, say what both sides compute to before you reach for a rewrite.

File: `chapters/40-dependent-types/exercises/01-ex1-map-keeps-the-length/MapKeepsLength.lean`

Done when: `./prove check 40-01-ex1` prints "goal met: pass".
