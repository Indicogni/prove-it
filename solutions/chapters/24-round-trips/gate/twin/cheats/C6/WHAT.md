<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Writes the right `Canonical`, then leaves `sorry` in its proof: the file builds with a warning.

Fails: the declaration still uses `sorry`, so the axiom check names `sorryAx` and the item is not passed (12-05).

lesson: 24-04
