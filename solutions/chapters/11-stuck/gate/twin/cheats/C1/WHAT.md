<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Leaves the bound on the bin as a `sorry` helper and proves Part 2 on top of it: the plan checks, so the gate should too.

Fails: "a proof that still has `sorry` (loadsIn_le, loadsIn_room)". A `sorry` in a helper reaches every theorem that uses it.

lesson: 11-04
