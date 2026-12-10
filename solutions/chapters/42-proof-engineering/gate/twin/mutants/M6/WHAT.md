<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Keeps the version-1 `show` in `oddSum_add_two`: it only restates the goal, so nothing about the library can break it.

Fails: against version 2: `show` accepts a restatement only if it is definitionally equal to the goal, and with `oddSum` sealed the two sides no longer unfold to each other. Rewriting twice with `oddSum_succ` reaches the same goal through the API.

lesson: 42-02
