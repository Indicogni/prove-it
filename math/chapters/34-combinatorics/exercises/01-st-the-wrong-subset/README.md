---
id: 34-01-st
tier: read-state
minutes: 6
lesson: 34-01
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The wrong subset

A teammate wanted to show that the size of `Finset.range 4` is at most the size of `{1, 2, 3, 4}`. Both sets have four elements, so they reached for the subset lemma `Finset.card_le_card`, and a few lines later they were stuck. Their attempt is `math/chapters/34-combinatorics/demos/WrongSubsetAttempt.lean`. Read its states: in your editor, put the cursor at the end of each line that ends `-- @at …` and watch the Infoview, or run

```sh
./prove goals math/chapters/34-combinatorics/demos/WrongSubsetAttempt.lean
```

Before you look, predict each answer from lesson 34-01. Then write in `ANSWERS.toml`, between the quotes:

1. `dead_line`: the tactic line after which no proof could finish. Copy the tactic, without the comment after it.
2. `missing`: the element of `Finset.range 4` that `{1, 2, 3, 4}` does not contain. Write the number.
3. `statement_true`: is the teammate's statement true? Write `yes` or `no`, in lower case.

Then open `RangeFourLe.lean` and prove the same statement by a route that compares the two sizes as numbers instead of the two sets. The proof must use `rw` to turn a size into a number; `simp`, `norm_num`, `aesop`, `trivial`, `grind` and the search tactics are refused in this item, because they would close the goal without your reading a size.

Files: `math/chapters/34-combinatorics/exercises/01-st-the-wrong-subset/RangeFourLe.lean` and `ANSWERS.toml` beside it.

Done when: `./prove check 34-01-st` prints "goal met: pass".
