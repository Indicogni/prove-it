<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Swaps the branches of `ite` in `eval`; both folding theorems still go through, so the folder is fine.

Fails: hidden checks evaluate choices whose flag is true and false. Both theorems relate `fold` to `eval`, so they hold for a wrong `eval` too.

lesson: 40-01
