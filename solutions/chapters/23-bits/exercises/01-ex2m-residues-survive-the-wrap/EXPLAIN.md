<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 23-01-ex2m · Model answer

`rw [UInt64.toNat_add]` turns the left side into `(a.toNat + b.toNat) % 2 ^ 64 % 8`; `omega` handles `%` by numerals (it treats `2 ^ 64` as a numeral) and closes the goal. On paper: write `s = a.toNat + b.toNat`. Then `s % 2^64 = s - q · 2^64` for some `q`, and `2^64 = 8 · 2^61`, so `s % 2^64` and `s` differ by a multiple of 8 and have the same remainder modulo 8. The statement holds for every pair, which is why it has no hypotheses and no witness.

`omega` alone fails, because `(a + b).toNat` is an atom to it, unrelated to `a.toNat` and `b.toNat`; `simp` and `grind` close the goal without showing the crossing, which is why the grader asks for `UInt64.toNat_add`. The argument needs 8 to divide `2 ^ 64`: for 9 it fails, since `2 ^ 63 + 2 ^ 63` wraps to 0 while `2 ^ 64` leaves 7 modulo 9.
