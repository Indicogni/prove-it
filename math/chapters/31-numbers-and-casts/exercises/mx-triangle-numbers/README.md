---
id: 31-mx
tier: mixed
minutes: 12
lesson: 31-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Triangle numbers

Stack coins in rows of 1, 2, 3, up to `n`: the stack is a triangle, and the number of coins is `sumTo n`, defined in the file by recursion on `n`. On paper the count is `n * (n + 1) / 2`. Prove that formula twice.

1. `two_mul_sumTo` (GAP `g1`): twice the sum is `n * (n + 1)`, in `ℕ`. Doubling keeps division out of the statement.
2. `sumTo_rat` (GAP `g2`): the sum, as a rational number, is `n * (n + 1) / 2`. In `ℚ` the half is exact, so the paper formula can be stated as it is written.

`aesop`, `exact?`, `apply?` and `hint` are turned off.

The file is `math/chapters/31-numbers-and-casts/exercises/mx-triangle-numbers/TriangleNumbers.lean`.

Done when: `./prove check 31-mx` prints "goal met: pass".
