<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Says only that the peak is one of the timings: the loop copies `m` from a cell, so the cell is the interesting half.

Fails: `kills_first`, `kills_last`, `kills_late` and `upper_of` cannot be proved. 3 and 4 are cells of `[3, 9, 4]`, so this definition accepts either as the peak, though 9 is above both.

lesson: 22-04
