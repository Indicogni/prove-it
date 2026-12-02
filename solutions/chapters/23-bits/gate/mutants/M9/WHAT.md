<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Proves `safeTransfer_iff` with `unfold safeTransfer` and a bare `grind`: it closes the goal with the library's own `UInt64` facts and never states where each guard is used. Refused by `names_used` (`UInt64.toNat_sub_of_le`) and, since round 2, by the gate's refusal of `grind`.

lesson: 23-04
