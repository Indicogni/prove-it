<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 23-04-st · Model answer

In the first case the guard `h : cost ≤ bal` does two jobs. At `a3` it is the evidence `UInt64.toNat_sub_of_le` needs, so `hsub` can say that `(bal - cost).toNat` is the true difference; at `a4` it is rewritten into `cost.toNat ≤ bal.toNat`, after which no hypothesis compares words. In the second case nothing says what `(bal - cost).toNat` is, and `omega` does not need to know: `h` makes both sides of the iff false. `safeCanAfford_smaller_fee` then follows in three lines, because the iff turns both checks into inequalities between natural numbers. It does not cover a fee that grows, or a balance that changes between two checks.
