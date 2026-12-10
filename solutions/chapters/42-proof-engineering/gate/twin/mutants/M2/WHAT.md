<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Keeps `have hk := oddSum_succ k` in `oddSum_pos`: the lemma still exists with the same statement.

Fails: against version 2, where the argument of `oddSum_succ` is implicit, so `oddSum_succ k` applies something that is not a function. `rw [oddSum_succ]`, or the named argument `oddSum_succ (n := k)`, works with either binder.

lesson: 42-04
