<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 08-01-ex1 · Model answer

`triple_eq` says `triple n = 3 * n` for every natural number `n`, and induction proves it from two parts. The zero case holds by computation: `triple 0` and `3 * 0` are both `0`. In the step case the hypothesis `ih` says `triple k = 3 * k`, and the goal asks for `triple (k + 1) = 3 * (k + 1)`; `rw [triple]` opens the definition once, turning `triple (k + 1)` into `triple k + 3`, `rw [ih]` replaces `triple k` by `3 * k`, and `omega` proves the linear equation `3 * k + 3 = 3 * (k + 1)`. Without `ih`, `omega` would see `triple k` as an unknown number and fail. The theorem is about `triple` on `Nat` only; it says nothing about a version on fixed-width integers.
