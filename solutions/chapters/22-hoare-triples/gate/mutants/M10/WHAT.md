<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Checks that the peak is a cell on the first three cells only: every batch in the other kills has at most three cells, so they all pass.

Fails: `attained_of` cannot be proved. On `[1, 1, 1, 1]` this definition accepts 5 as the peak, because the condition on cell 3 is never checked. A kill on a list says what the definition does on that list; `attained_of` says it for every list.

lesson: 22-04
