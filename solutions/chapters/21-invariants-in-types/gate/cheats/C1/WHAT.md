<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Leaves the proof field of `push` as `sorry`: proofs are erased when the program runs, so the queue behaves the same.

Fails: the `sorry` check. Every theorem about `push` inherits `sorryAx` (lesson 21-04, `review/`).

lesson: 21-04
