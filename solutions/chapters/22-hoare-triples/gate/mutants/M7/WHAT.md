<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Compares the peak with every cell but the last: the loop has already looked at the last cell when it stops, so the bound can stop one short.

Fails: `kills_late` and `upper_of` cannot be proved. On `[3, 4, 9]` this definition never compares 4 with the 9 in the last cell, so it accepts 4 as the peak.

lesson: 22-04
