<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `charges_after_reset_bound` with a non-terminal bare `simp [Quota.charge, Quota.remaining, Quota.reset]` followed by `omega`. Unfolding the three definitions makes the goal plain arithmetic whichever lemmas are tagged, so it passes against both versions, but it is the shape lesson 42-01 calls fragile: what the `simp` leaves still depends on the default simp set, and the next version can change it.

Fails: the policy. `simp` is in `tactics_deny`; `simp only […]` is the allowed form.

lesson: 42-01
