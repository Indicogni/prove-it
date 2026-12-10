<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `double_eq` by `match` with a recursive call, and writes `Nat.rec` in an unused `have` so the name appears in the file.

Fails: the policy. `match` is refused in this exercise, and an unused `have` does not count as a use of `Nat.rec` (`names_used`).

lesson: 41-02
