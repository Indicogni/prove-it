<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Gate 40 twin paper item: one slot of a transposed grid

This part is graded by you, against "40-gate-twin paper rubric" in
`chapters/40-dependent-types/HINTS.md`. Write it after the file passes, in your own `NOTES.md`
(`./prove notes 40`) or on paper, then open the rubric.

## 1. The slot formula, on paper

Take the grid with rows `[1, 2, 3]` and `[4, 5, 6]`. Compute `transpose` of it by hand from your
definition, one equation at a time, and write each intermediate grid. Then prove in prose, by
induction on the rows, that slot `i` of column `j` of `transpose rows` is slot `j` of row `i`, for
every grid. In the step, split on whether `i` is the first slot or a later one, and say what your
lemma about `zipWith` contributes in each case.

## 2. Why the empty grid has `n` columns

`transpose` of a grid with no rows is `n` empty columns, not an empty list of columns. Say which
part of the type of `transpose` forces this, and what goes wrong for `get_transpose` if the rows
could be empty but the columns had a different length.

## 3. What the types did, and what they could not

`zip` cannot return a batch of the wrong length, and it cannot pair a value with one of the wrong
type. Name one wrong `zip` that still compiles, and the theorem or hidden check that refuses it.
Then name one property of `transpose` that the gate does not state, for example what happens when
it is applied twice, and say whether you could state it with the definitions in the file.
