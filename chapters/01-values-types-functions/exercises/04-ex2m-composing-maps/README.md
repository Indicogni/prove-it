---
id: 01-04-ex2m
tier: core
minutes: 8
lesson: 01-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Composing maps

On paper, the composite g ∘ f of two maps f : A → B and g : B → C sends x to g(f(x)): first f, then g. Nobody writes the sets A, B and C next to the ∘; they are clear from f and g. In Lean the sets become types, and the types become implicit arguments, which Lean fills from `f` and `g`. You write the composite once, for all types.

1. `compose g f` is g ∘ f. Its signature is supplied: `f : α → β`, `g : β → γ`, and the result has type `α → γ` (`α`, `β`, `γ` are read "alpha", "beta", "gamma"). Write the body as a `fun` that sends `x` to the right value.
2. `thrice f` applies `f` three times. Write its body as a `fun` too.
3. Before you run the check, predict `compose square double 3` and `compose double square 3` on paper (`double n` is `n + n`, `square n` is `n * n`). Do they agree?

In each GAP, replace `sorry` with your expression and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Only the GAP regions are yours.

What the hidden checks evaluate: `compose` with `square` and `double` in both orders, and with two maps between different types (adding `!` to a text, then taking its length); `thrice` on `double`, on `square` and on `exclaim`.

To try the file in your browser first, use the live link on this exercise's card in the lesson.

Repo path: `chapters/01-values-types-functions/exercises/04-ex2m-composing-maps/ComposeMaps.lean`

Done when: `./prove check 01-04-ex2m` prints "goal met: pass".
