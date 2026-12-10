<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Makes `before` unfold and call `decide`, which settles any two clock times written as numbers; the two theorems with variables are proved by hand.

Fails: `decide` needs numerals, and the hidden checks with a variable hour, such as `(h, 59) ≺ (h + 1, 0)`, stop with a `decide` error.

lesson: 43-03
