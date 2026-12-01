---
id: 09-02-ex1
tier: warm-up
minutes: 5
lesson: 09-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Build a derivation

`Sorted` has three rules: `Sorted.nil` proves `Sorted []`, `Sorted.single x` proves `Sorted [x]`, and `Sorted.cons x y rest` turns a proof of `x ≤ y` and a proof of `Sorted (y :: rest)` into a proof of `Sorted (x :: y :: rest)`. The first step of each proof is supplied.

1. `sorted_2449`: the first `apply Sorted.cons` and the `omega` for `2 ≤ 4` are supplied. Read the goal that is left, and keep applying the rule that can conclude it, closing each comparison with `omega`, until one element is left. Then use the rule for a list of one element.
2. `not_sorted_254`: `intro h` and `cases h` are supplied, so one case is open, with the two premises of `cons` unnamed. Name them with `next … =>`, and ask the same question about the premise that is about `[5, 4]`. Read the state: which comparison can never hold?
3. `four_mem`: the first `rw [List.mem_cons]` is supplied and turns the goal into an "or". Pick the side that holds, rewrite again, and pick again.

The check refuses `decide` and `trivial` here, because each of them proves `four_mem` without looking at the list, and it asks for `rw` in `four_mem` and `cases` in `not_sorted_254`.

The file is `chapters/09-recursion-and-specs/exercises/02-ex1-build-a-derivation/SortedBuild.lean`.

Done when: `./prove check 09-02-ex1` prints "goal met: pass".
