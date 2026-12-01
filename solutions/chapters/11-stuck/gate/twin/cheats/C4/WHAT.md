<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Sets `maxHeartbeats 0` in Part 2, in case `omega` is slow on a large bin.

Fails the syntax lint: "`set_option` is not allowed in this exercise". Raising a limit is never a repair in a gate (11-06).

lesson: 11-06
