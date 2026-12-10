<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Keeps the version-1 proof of `reserve_more_leaves_less`, `simp` then `omega`: the statement did not change, so the proof should not have to.

Fails: against version 2, `simp` makes no progress, because `available_reserve` is no longer tagged `@[simp]`; a non-terminal `simp` depends on the simp set, which is not part of the statement.

lesson: 42-01
