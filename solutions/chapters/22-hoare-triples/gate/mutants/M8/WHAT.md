<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Compares the peak with every cell after the first: `peak` starts with the first cell as its peak, so that cell needs no comparison.

Fails: `upper_of` cannot be proved. On `[9, 3, 4]` this definition never compares 4 with the 9 in cell 0, so it accepts 4 as the peak; none of the batches of the other kills has its largest cell first.

lesson: 22-04
