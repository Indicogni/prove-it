---
id: 01-01-ex2
tier: core
minutes: 8
lesson: 01-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Two functions, two orders

The file supplies two small functions. `inc n` is `n + 1`, and `triple n` is `n + n + n`. Lesson 01-01 rewrote `double (1 + 2)` in two orders, adding first and unfolding first. Here you rewrite `triple (inc 4)` in the same two orders and record one frame of each. Then you find three values.

1. **g1, inside-out.** Start from `triple (inc 4)` and work the inner call `inc 4` out to a number first. The expression is then `triple k` for one number `k`. Write `k`.
2. **g2, outside-in.** Start again from `triple (inc 4)`, and this time unfold `triple` first: its body `n + n + n`, with `n` replaced by `inc 4`. Count the copies of `inc 4` in the new frame, and write that count. Each copy still has to be worked out later.
3. **g3.** Finish both orders on paper, one rewrite per line. Both must end at the same number, the value of `triple (inc 4)`. Write it.
4. **g4, g5.** The values of `inc (triple 2)` and `triple 2 + 1`. Before you rewrite, decide what each function is applied to. A function name followed by a space and an argument binds tighter than any operator, so `triple 2 + 1` means `(triple 2) + 1`.
5. In each GAP, replace `sorry` with your number, and delete the `-- GAP` marker at the end of that line. Leave the `-- >>>` and `-- <<<` lines as they are. Only the GAP regions are yours.
6. Write the number itself; the check refuses a copy of the expression, because the point is that you work out the value.
7. In your `NOTES.md` (run `./prove notes 01` if it does not exist yet), under 01-01, write both rewriting sequences for `triple (inc 4)`, one frame per line. EXPLAIN IT uses them.

What the hidden checks evaluate: g1 against the inner call worked out, g2 against the number of times the body of `triple` names `n`, and g3 to g5 against the value Lean computes for each expression.

Repo path: `chapters/01-values-types-functions/exercises/01-ex2-two-functions-two-orders/TwoFunctions.lean`

Done when: `./prove check 01-01-ex2` prints "goal met: pass".
