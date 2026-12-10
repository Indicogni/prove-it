<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Splits on whether the remainder is 0 with `by_cases` and lets `simp` compute the match from the negated equation, never splitting on the remainder itself.

Fails: the policy. `check_slot_zero` must use `cases`.

lesson: 40-02
