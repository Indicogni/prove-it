<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
A lookup table: `fromBytesLE` returns the right number for the four lists the README used to list (`[187, 1]`, `[13, 12, 11, 10]`, `[]`, `[255, 255]`) and 0 for every other list. The hidden checks on `[7]`, `[1, 2, 3]`, `[1, 0, 0, 0, 1]` and the 2000-number round trip must refuse it.

lesson: 23-00
