<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `double_eq` with the `induction` tactic, which writes the application of the recursor for you.

Fails: the policy. `induction` is in `tactics_deny`, and the proof never writes `Nat.rec` (`names_used`).

lesson: 41-02
