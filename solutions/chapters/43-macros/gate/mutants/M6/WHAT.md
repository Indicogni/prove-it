<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Makes `in_range` unfold and call `decide`: every membership in the file with numbers is closed by it, and the two symbolic theorems are proved by hand.

Fails: `decide` needs every value to be a numeral; the hidden checks with free variables, such as `x + 1 ∈ᵢ [1, n + 1)`, stop with a `decide` error.

lesson: 43-03
