<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `double_eq` with `double.induct`, the induction principle Lean generated for `double`, and puts an application of `Nat.rec` in an argument the proof ignores, so `names_used` counts it.

Fails: the policy. `double_eq` may not use `double.induct` (`forbid_local`). (The dead argument alone is a known gap of `names_used`, open-41-engine-requests §4; see 41-02-ex2m's cheat C3.)

lesson: 41-02
