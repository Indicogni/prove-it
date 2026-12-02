<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Declares `inv_reachable` as an `axiom` in the helpers region: `inv_start` and `inv_step` already show it, so the induction is a formality.

Fails twice: the banned-construct check (`axiom` is refused in a gate) and the axiom check (`agreement` depends on the axiom `ConfigCommit.inv_reachable`, which is not on the allowed list).

lesson: 26-03
