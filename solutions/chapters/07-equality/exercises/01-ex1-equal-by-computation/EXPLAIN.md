<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 07-01-ex1 · Model answer

Each equation holds because both sides compute to the same term, using only the definitions. In `add_two` the number on the right of `+` is the numeral `2`, so the second line of `+` applies twice and the first line once, and `rfl` sees the same term on both sides. In `peano_add_one`, `unfold MyNat.add` replaces the outer call by the `match` on the second number; `succ zero` selects the successor row, leaving `(m.add MyNat.zero).succ = m.succ`, which `rfl` finishes. In `mul_zero_free`, `n * 0` is `0` by the first line of `*`, so `change 0 = 0` is accepted and `rfl` closes it. None of these says anything about `0 + n` or `0 * n`, where the unknown sits on the side the definitions look at.
