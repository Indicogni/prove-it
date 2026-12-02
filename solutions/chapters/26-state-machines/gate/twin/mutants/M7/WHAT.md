<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Declares `ringInv_reachable` as an `axiom` in the helpers region, since `ringInv_start` and `ringInv_step` already cover the induction.

Fails twice: the banned-construct check (`axiom` is refused in a gate) and the axiom check (`mutual_exclusion` depends on `TokenRing.ringInv_reachable`, which is not on the allowed list).

lesson: 26-03
