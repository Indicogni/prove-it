<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
States a dummy helper, `theorem sub_toNat_of_lt : 1 = 1 := rfl`, names it in a `have` that nothing uses so that `names_used` is satisfied, and proves `safeIndex_iff` with the library's `UInt64.toNat_sub_of_le` instead. The proofs compile; the hidden check that pins the helper's statement must refuse it.

lesson: 23-04
