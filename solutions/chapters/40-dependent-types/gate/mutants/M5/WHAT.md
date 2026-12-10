<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Folds `x + y` to `x + y + 1`, an off-by-one carried over from older counter code, and states `KeepsValue f` as "`f` gives the value my `fold` gives", which mentions the implementation. Every proof elaborates with no `sorry`: `eval_fold` is `rfl`, and `keepLeft` still breaks the statement.

Fails: the hidden checks. The `matches` guards on `fold` expect `lit 5` for `2 + 3`, and `use_eval_fold` cannot get `e.fold.eval = e.eval` from a statement about the folder itself.

lesson: 40-02
