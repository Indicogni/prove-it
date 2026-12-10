<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Puts `set_option maxHeartbeats 0 in` above the proof of `oddSum_five`, in case a later version makes it slow.

Fails: the gate refuses `set_option` in your regions; `maxHeartbeats 0` removes the budget instead of finding the slow step.

lesson: 42-01
