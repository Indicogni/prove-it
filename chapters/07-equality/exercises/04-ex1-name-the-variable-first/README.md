---
id: 07-04-ex1
tier: warm-up
minutes: 5
lesson: 07-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Name the variable first

Three equations, each behind a binder. In each, the variable must have a name in the context before `rw` or `exact` can use it.

1. `times_one_fun`: the function that multiplies its input by one is the function that returns its input. Give the input a name with `funext`, then rewrite with `Nat.mul_one`.
2. `mul_one_add_zero_all`: for every `x`, `x * 1 + 0 = x`. Here the binder is `∀ x,`, so the move that names `x` is the one from lesson 04-03. Then finish: two rewrites do it (look at the goal after each one), and so does `exact` with one library fact, because `+ 0` computes away and `exact` sees through computation.
3. `ext_of_pointwise`: two functions `f` and `g` that agree at every input are equal. This is what `funext` does, so use it, and finish with the hypothesis `h` at your new variable.

The file is `chapters/07-equality/exercises/04-ex1-name-the-variable-first/NameTheVariable.lean`. Each theorem must use the move this lesson teaches: `funext` for the two equations between functions, `intro` for the `∀`.

Done when: `./prove check 07-04-ex1` prints "goal met: pass".
