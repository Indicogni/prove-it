<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 40-01-ex1 · model answer

Each proof is an induction on the vector, because `map` and `toList` are both defined by recursion on it. In the `nil` case both sides compute to the same empty vector or empty list, so `rfl` closes it. In the `cons` case both sides compute to a value in front of a smaller expression: `show` writes that computed form, with the same head on each side, and `rw [ih]` makes the two tails equal. The length never needs a proof: the type of `map` says it is unchanged, and Lean checked each case of `map` against that when it accepted the definition. `simp [Vec.map, Vec.toList, ih]` would also close each `cons` case.
