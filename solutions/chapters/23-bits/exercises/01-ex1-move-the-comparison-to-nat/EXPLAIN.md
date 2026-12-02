<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 23-01-ex1 · Model answer

`rw [UInt64.le_iff_toNat_le] at h` turns `h : a ≤ b`, a comparison of two `UInt64` words, into `h : a.toNat ≤ b.toNat`, a comparison of two natural numbers; `exact h` then closes the goal, and `omega` works too, because it can now read `h`. Before the rewrite, `omega` listed `a.toNat` and `b.toNat` as atoms but nothing from `h` (`demos/OmegaBlindToUInt.lean`), so its counterexample had `a.toNat > b.toNat`.

Why `names_used` asks for the lemma: `≤` on `UInt64` is defined through the numbers the words hold, so `exact h` with no rewrite is accepted by the kernel as it stands, by unfolding definitions. That proof depends on how the library happens to define `≤` today and teaches nothing about crossing to `Nat`; the lemma is the stable interface, and it is what the later proofs of the chapter need when `omega` must read the hypothesis. `grind` closes the goal too, without showing the crossing.

The theorem says nothing about offsets beyond the two words, and nothing about a reader that compares offsets in another type.
