---
id: 30-04-st
tier: read-state
minutes: 6
lesson: 30-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Read the instance tree

Lesson 30-04 reads Lean's search for `Semifield ℝ`. Here you read the same kind of search for the rational numbers `ℚ`, from its raw trace, without a tree drawn for you. The file `math/chapters/30-meeting-mathlib/demos/RationalInstances.lean` pins `#synth LinearOrder ℚ` and the trace of `#synth Semifield ℚ`. Open it in your editor and put the cursor on each `#synth` line, or read the comments above them, then write in `ANSWERS.toml`, between the quotes:

1. `first_instance`: in the search for `Semifield ℚ`, the name of the first instance Lean applies.
2. `subgoal`: the smaller goal that instance opens, as Lean prints it.
3. `answered_by`: the name of the declaration that answers that smaller goal.
4. `linear_order`: the name of the instance `#synth LinearOrder ℚ` reports.

Then open `SlotByName.lean`. Its theorem is the two-squares inequality over `ℚ`, and the GAP asks for one `exact` line in the spelled-out form of lesson 30-04, `@two_mul_le_add_sq ℚ _ _ _ _ _ _ p q`, with the second `_` (the `LinearOrder ℚ` slot) replaced by the name you wrote for question 4. Before you check, predict: what does Lean say if you put the answer to question 3 in that slot instead? Then try it, and read which slot the message names. The search tactics are turned off here: the point is to read the name, not to let Lean find it.

Files: `math/chapters/30-meeting-mathlib/exercises/04-st-read-the-instance-tree/SlotByName.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 30-04-st` prints "goal met: pass".
