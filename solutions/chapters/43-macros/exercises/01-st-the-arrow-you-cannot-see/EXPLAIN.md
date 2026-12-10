<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 43-01-st · Model answer

After `intro n` the goal is `n > 0 → n - 1 ≠ n`: the bounded quantifier `∀ n > 0` hid one arrow. After `intro hn`, `hn : n > 0` and the goal `n - 1 ≠ n` shows no arrow, but `≠` is `Ne`, which unfolds to `n - 1 = n → False`, so one more `intro heq` is possible and leaves `False`. `omega` then refutes `heq` with `hn`: on `Nat`, `n - 1 = n` holds only for `n = 0`. Without `hn` the statement is false, because `0 - 1 = 0` on `Nat`.
