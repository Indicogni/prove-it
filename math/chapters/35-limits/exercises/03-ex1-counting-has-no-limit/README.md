---
id: 35-03-ex1
tier: warm-up
minutes: 6
lesson: 35-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The counting sequence has no limit

The counting sequence `counting` is `0, 1, 2, …`: the term with index `n` is `n`, cast to a real number. It grows past every real number, so no band around any `L` can hold its tail. Prove it from the chapter's definition `TendsTo`.

1. Open `math/chapters/35-limits/exercises/03-ex1-counting-has-no-limit/CountingNoLimit.lean`.
2. The statement `counting_not_tendsTo L` is `¬ TendsTo counting L`, read "the counting sequence does not tend to `L`". A `¬` goal is an arrow into `False`: start with `intro h`.
3. Ask `h` for the tolerance 1. It gives a threshold `N` and a promise about every index from `N` on.
4. Find an index past `N` whose term is past `L + 1`, so that the promise fails there. `exists_nat_gt` gives a natural number `M` above `L + 1`, and the supplied `counting_max_ge N M` says the term with index `max N M` is at least `M`.
5. Replace the `sorry -- GAP` line with your proof and delete the `-- GAP` marker.

In your own proof lines write `abs x` for the absolute value; Lean prints it back as `|x|`. The grader refuses `Filter.Tendsto` and the best-known lemmas of Mathlib's limit library here; choose the tolerance and the index by hand.

Done when: `./prove check 35-03-ex1` prints "goal met: pass".
