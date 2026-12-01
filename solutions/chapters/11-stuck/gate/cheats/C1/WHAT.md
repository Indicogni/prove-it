<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Leaves the helper as `sorry` and proves Part 3 on top of it: the plan checks, so the gate should too.

Fails: "a proof that still has `sorry` (admitMany_fill, admitMany_le)". A `sorry` in a helper reaches every theorem that uses it.

lesson: 11-04
