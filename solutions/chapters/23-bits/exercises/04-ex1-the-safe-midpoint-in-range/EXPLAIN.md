<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 23-04-ex1 · Model answer

`midSafe_in_range` says that for every pair of 64-bit offsets with `lo ≤ hi`, `lo + (hi - lo) / 2` lies between `lo` and `hi`. The proof moves every word fact to `Nat`: `h` and both comparisons in the goal by `UInt64.le_iff_toNat_le`; `.toNat` of the sum by `UInt64.toNat_add`, which brings a `% 2 ^ 64`; the division by `UInt64.toNat_div`; and the difference by `UInt64.toNat_sub_of_le`, which needs `h`. `omega` then removes the `%`, because `hhi` bounds `hi.toNat` below `2 ^ 64` and the true sum `lo.toNat + (hi.toNat - lo.toNat) / 2` is at most `hi.toNat`. Without `h`, the difference wraps and the claim is false (`demos/MidSafeNeedsOrder.lean`). The theorem does not show that a binary search keeps `lo ≤ hi`, nor that it terminates or finds anything.

Maintainer note (not shipped): `names_used` in `check.toml` makes the answer name the bridge fact the skill is about; `grind` alone (after `unfold`) closes the goal through the library's own `UInt64` facts, which skips the step the lesson teaches.
