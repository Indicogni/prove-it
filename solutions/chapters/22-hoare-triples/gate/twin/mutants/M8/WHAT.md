<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Checks that the answer's cell holds the ID only for answers in the first three cells: every log in the other kills is short, so they all pass.

Fails: `found_of` cannot be proved. On `[1, 2, 3, 4, 5]` this definition accepts index 3 as the first match of an ID that is not in the log, because the cell at index 3 is never checked. A kill on a log says what the definition does on that log; `found_of` says it for every log.

lesson: 22-04
