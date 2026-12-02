---
id: 32-mx
tier: mixed
minutes: 12
lesson: 32-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Triangles in a set

Stack dots in rows of 1, 2, 3, … up to `n`: the number of dots is the `n`-th triangle number, `triangle n`, defined in the file by adding one row at a time. The numbers start 0, 1, 3, 6, 10. Two copies of the triangle make a rectangle `n` dots by `n + 1` dots, which suggests a formula.

1. Prove `triangle_mem`: for every `n`, `triangle n` is in the set `{m | 2 * m = n * (n + 1)}`.

`aesop`, `exact?`, `apply?` and `hint` are turned off for this item.

The file is `math/chapters/32-sets-and-functions/exercises/mx-triangles-in-a-set/TriangleSet.lean`.

Done when: `./prove check 32-mx` prints "goal met: pass".
