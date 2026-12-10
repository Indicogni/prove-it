<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Wraps the case analysis of `covered_apply` in `set_option maxHeartbeats 0 in`, so that a slow version can never time it out.

Fails: the gate refuses `set_option` in your regions; `maxHeartbeats 0` removes the budget instead of finding the slow step.

lesson: 42-01
