---
id: 01-04-ex1
tier: warm-up
minutes: 5
lesson: 01-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Who fills alpha

The file supplies two functions whose type argument `α` (read "alpha") sits in curly braces: `always n`, the constant function, which takes one more argument of type `α`, ignores it and returns `n`; and `twice f x`, which is `f (f x)`. It also supplies `exclaim`, which adds `!` to a piece of text, and `doubleInt`, which doubles an integer. You write four definitions from them. Each one has its type already written; you write only the part after `:=`.

1. `fiveForText : String → Nat` ignores a piece of text and returns 5. Build it from `always`, and give `α` yourself with a named argument, `(α := …)`.
2. `fiveForBool : Bool → Nat` does the same for a `Bool`. This time give `α` with `@`, which makes every argument of `always` explicit, in order.
3. `shout : String → String` adds two exclamation marks. Build it from `twice` and `exclaim`, and let Lean fill `α`.
4. `quadrupleInt : Int → Int` multiplies an integer by four. Build it from `twice` and `doubleInt`, and let Lean fill `α`.

In each GAP, replace `sorry` with your expression and delete the `-- GAP` marker at the end of that line. Leave the lines that start with `-- >>>` and `-- <<<` as they are. Only the GAP regions are yours; `./prove check` refuses an edit anywhere else.

The check refuses `fun` and a type written after a colon, since either would skip `always` and `twice`. It also checks who fills `α` in each definition. In `fiveForText` and `fiveForBool` the declared type would let Lean fill `α` on its own, so a plain `always 5` computes the same function there; the check refuses it, because filling `α` yourself is the skill. `fiveForText` must name `String` and may not use `@`, `fiveForBool` must name `Bool` and may not use `(α := …)`, and `shout` and `quadrupleInt` may use neither, since Lean fills `α` there. `NOTES.md` asks you who filled it in each definition.

What the hidden checks evaluate: each definition at two inputs (`fiveForText` on two texts, `fiveForBool` on both Booleans, `shout` on two texts, `quadrupleInt` on a positive and a negative integer), compared with the value it should have.

To try the file in your browser first, use the live link on this exercise's card in the lesson. In your editor, hover over `always` or `twice` in your answer to see the type Lean chose for `α`.

Repo path: `chapters/01-values-types-functions/exercises/04-ex1-who-fills-alpha/FillAlpha.lean`

Done when: `./prove check 01-04-ex1` prints "goal met: pass".
