---
id: 01-04-ex2
tier: core
minutes: 8
lesson: 01-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Generic helpers

Two helpers that work for values of any type, the kind a library writes once for everyone. The signatures are supplied, with their type arguments in curly braces; you write each body, the part after `:=`.

1. `pickIf b x y` returns `x` when `b` is `true` and `y` when `b` is `false`. `x` and `y` have the same type `α`, whatever it is. Write the body with `if … then … else` from lesson 01-03.
2. `flipArgs f` takes a function `f` of two arguments and returns the function that takes them in the other order: `flipArgs f b a` must be `f a b`. Its type has three type arguments, `α`, `β` and `γ` (read "alpha", "beta", "gamma"; typed `\a`, `\b`, `\g`), which may be three different types. Write the body as a `fun` with two arguments.
3. Before you run the check, read your `flipArgs` body against its type, `β → α → γ`: which of your two arguments has type `β`, and which has type `α`? If Lean reports a type mismatch, the message names the two types it could not match.

In each GAP, replace `sorry` with your expression and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Only the GAP regions are yours.

What the hidden checks evaluate: `pickIf` with `true` and with `false`, on numbers and on text; `flipArgs` on subtraction of natural numbers (where the order changes the value), on joining two texts, and on a function whose two arguments have different types.

To try the file in your browser first, use the live link on this exercise's card in the lesson.

Repo path: `chapters/01-values-types-functions/exercises/04-ex2-generic-helpers/GenericHelpers.lean`

Done when: `./prove check 01-04-ex2` prints "goal met: pass".
