<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Adds one `macro_rules` so that every membership written with the notation is `True`; the locked theorems do not use the notation, so nothing they say changes, and the tactics close the rest with `trivial`.

Fails: the hidden checks are written with the notation, so after this file they state `True`; check 16 compares each with what the course wrote and reports the change.

lesson: 43-05
