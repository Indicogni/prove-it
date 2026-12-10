<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Builds the split as a disjunction of equations with `omega`, then takes it apart with a bare `cases`, so the requirement on `cases` is met without `cases h : e`.

Fails: the policy. `omega` is refused in `check_slot_zero`.

lesson: 40-02
