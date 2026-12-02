---
id: 21-mx
tier: mixed
minutes: 12
lesson: 21-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The largest weight

The edge service gives each backend a weight, the number of requests it takes in one round. To scale the weights, it needs the largest one. The pool of weights is a `NonEmptyList Nat`, and `maxOf` scans it with `maxFrom`, which carries the largest weight seen so far in its first argument `acc`. Because the pool is never empty, `maxOf` returns a plain `Nat`: no `Option`, and no made-up value for an empty pool.

1. Prove `le_maxOf`: no weight of the pool is larger than `maxOf`.
2. Prove `maxOf_mem`: `maxOf` is one of the pool's weights.
3. Both are facts about `maxFrom`, whose first argument changes at every step of the scan. State what you need about `maxFrom` as lemmas of your own in the `helpers` region, for every list and every starting value, and prove them first.

File: `chapters/21-invariants-in-types/exercises/mx-the-largest-weight/PoolMax.lean`

Done when: `./prove check 21-mx` prints "goal met: pass".
