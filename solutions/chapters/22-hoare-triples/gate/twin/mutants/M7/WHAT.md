<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Checks only the first two cells before the answer for an earlier match: every log in the other kills has the ID at index 0 or 1 when it is there, so they all pass.

Fails: `before_of` cannot be proved. On `[7, 9, 3, 3]` this definition accepts index 3 for the ID 3, though cell 2 already holds it. A kill on a log says what the definition does on that log; `before_of` says it for every log.

lesson: 22-04
