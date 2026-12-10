<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Writes the comparison as a `notation` at level 50, the level the interface asks for; the arguments need no level of their own.

Fails: an argument written without a level takes everything to its right, so in `(h, 10) ≺ (h, 20) ∧ (h, 20) ≺ (h + 1, 0)` the right side of the first `≺` swallows the `∧`, and that hidden check does not elaborate.

lesson: 43-02
