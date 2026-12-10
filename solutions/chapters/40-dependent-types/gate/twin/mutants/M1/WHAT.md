<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Builds each column by appending the row's value at the bottom with `snoc`: same columns, and appending reads more naturally. `GetTranspose` is stated against this `transpose` itself ("the slots of `tr rows` are the slots of my `transpose rows`"), so `get_transpose` is `rfl` and every proof elaborates with no `sorry`.

Fails: the hidden checks. The grid guards on the 2 × 3 and 2 × 2 grids find the columns with the rows in reverse order, and `use_get_transpose` cannot get the course's statement from one about the transposer itself.

lesson: 40-02
