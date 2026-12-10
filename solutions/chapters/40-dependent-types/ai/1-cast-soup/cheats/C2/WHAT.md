<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Rewrites with `append_assoc_cast` and straight back, then closes the goal with `append_assoc_toList`: the cast statement is named but its cast is never removed.

Fails: the policy. `toList_from_cast` must use `toList_cast` (`names_used`) and may not use `append_assoc_toList` (`forbid_local`).

lesson: 40-04
