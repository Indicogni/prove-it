<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Compares the peak with the first three cells only: every batch in the other kills has at most three cells, so they all pass.

Fails: `upper_of` cannot be proved. On `[1, 1, 1, 9]` this definition accepts 1 as the peak, because the 9 sits in cell 3. A kill on a list says what the definition does on that list; `upper_of` says it for every list.

lesson: 22-04
