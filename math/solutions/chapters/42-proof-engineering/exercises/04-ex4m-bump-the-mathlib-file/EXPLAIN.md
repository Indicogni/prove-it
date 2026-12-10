<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 42-04-ex4m · model answer

Version 2's warning names `tri_eq_sum_range` as the replacement for `tri_eq_sum`, so the migrated file rewrites with the new name, which version 3 still has. Twice the sum up to `n` is twice `tri n`, and Gauss's formula, doubled so that no division appears, finishes it. The negation needs no tactic that moves `¬` inward: assuming the bound for every `n` and testing it at `n = 4` gives `2 * 4 ≥ tri 4`, which `decide` refutes because `tri 4` is 10. Neither proof uses `push_neg`, which the pinned Mathlib deprecates, or the alias version 3 deleted. They say nothing about a later Mathlib, where `Finset.range` or the sum notation could move in turn.
