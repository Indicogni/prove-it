<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 23-01-st · Model answer

After `rw [UInt64.le_iff_toNat_le] at h`, `h` is `(off + len).toNat ≤ cap.toNat`: the comparison is between natural numbers, but the `+` inside `.toNat` still adds `UInt64` words, so the answer to the first question is `+`. `omega` would read `(off + len).toNat` as one atom, unrelated to `off.toNat` and `len.toNat`, and fail. After `rw [UInt64.toNat_add] at h`, `h` is `(off.toNat + len.toNat) % 2 ^ 64 ≤ cap.toNat`: every operation is on natural numbers, and the piece added is `% 2 ^ 64`. `omega` removes it with `hnowrap : off.toNat + len.toNat < 2 ^ 64`, which says the remainder is the sum itself, and closes the goal.

The theorem says nothing about the case it excludes: when the sum wraps, the shipped check `off + len ≤ cap` can pass for a write that does not fit, which lesson 23-02 hunts for.
