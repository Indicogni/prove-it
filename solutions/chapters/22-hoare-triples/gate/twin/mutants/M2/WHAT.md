<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Says only that no earlier cell holds the ID: the loop stops at the first match, so "nothing before it" is the part that matters.

Fails: `kills_wrong_cell` and `found_of` cannot be proved. Index 0 of `[7, 3]` has nothing before it, so this definition accepts it, though the cell there is 7.

lesson: 22-04
