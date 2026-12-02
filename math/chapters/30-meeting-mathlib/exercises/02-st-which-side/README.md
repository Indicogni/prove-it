---
id: 30-02-st
tier: read-state
minutes: 6
lesson: 30-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Which side

A teammate needed `z + x ≤ z + y` from `h : x ≤ y`, over the real numbers. `z` is added on the left of both sides, so they guessed `add_le_add_left`, found that the name exists, and wrote one line. Lean refused it. Their attempt is `math/chapters/30-meeting-mathlib/demos/WrongSideGuess.lean`. Read Lean's message in your editor, or run

```sh
./prove check math/chapters/30-meeting-mathlib/demos/WrongSideGuess.lean
```

Then read the cards for `add_le_add_left` and `add_le_add_right`, and two cards the lesson did not print, `le_max_iff` and `lt_of_lt_of_le`, either in `math/chapters/30-meeting-mathlib/demos/NameCards.lean` or with `#check` in a scratch file. Write in `ANSWERS.toml`, between the quotes:

1. `side`: on which side of `x` and of `y` does Mathlib's `add_le_add_left h z` put `z`? Write `left` or `right`.
2. `closer`: the name of the Mathlib lemma that closes `z + x ≤ z + y` when it is applied as `<name> h z`.
3. `max_connective`: the card of `le_max_iff` is an iff. On the right of its `↔`, are the two facts joined by "and" or by "or"? Write `and` or `or`. Compare it with the card of `max_le_iff`, which the lesson printed.
4. `first_hypothesis`: the relation in the first hypothesis of `lt_of_lt_of_le`, the argument `hab` on its card: write `<`, `≤` or `=`.

Then open `WhichSide.lean` and repair the teammate's line inside the GAP, as one `exact` line. The search tactics are turned off here: the point is to read the card, not to let Lean find the lemma.

Files: `math/chapters/30-meeting-mathlib/exercises/02-st-which-side/WhichSide.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 30-02-st` prints "goal met: pass".
