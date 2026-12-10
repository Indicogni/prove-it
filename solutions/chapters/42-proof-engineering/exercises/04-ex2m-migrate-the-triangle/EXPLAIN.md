<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 42-04-ex2m · model answer

`tri (2 * k)` is `k * (2 * k + 1)`: Gauss's formula at `2 * k` says that twice it is `2 * k * (2 * k + 1)`, and halving needs no division once the factor 2 is pulled out with `Nat.mul_assoc`. One more step, `tri_add_one`, adds `2 * k + 1`, which gives `(k + 1) * (2 * k + 1)`. Each divisibility claim is then a product with the divisor as a factor, `Nat.dvd_mul_right`. The proofs cite only `two_mul_tri`, `tri_add_one` and core lemmas, which both versions have, and no `simp` relies on a tag that version 3 removed. They say nothing about a version 4, or about `tri` with any other definition: change the recursion and `tri_add_one` changes with it.
