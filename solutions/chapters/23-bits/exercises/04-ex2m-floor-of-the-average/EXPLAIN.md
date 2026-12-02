<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 23-04-ex2m · Model answer

`midSafe_toNat` says that for 64-bit words with `lo ≤ hi`, `lo + (hi - lo) / 2`, read as a natural number, is ⌊(lo + hi) / 2⌋ of the two numbers: the identity a + ⌊(b − a) / 2⌋ = ⌊(a + b) / 2⌋ for a ≤ b, computed without ever forming a + b. The proof rewrites `.toNat` of the sum (`% 2 ^ 64`), of the division, and of the difference (which needs `h`); `omega` then uses the bound `hi.toNat < 2 ^ 64` to remove the `%`, and proves the identity of floors. The hypothesis `lo ≤ hi` is what makes the difference honest; without it `hi - lo` wraps and the identity fails. The theorem is about this Lean function and these words; it does not cover `lo > hi`, and it says nothing about the speed or correctness of a search that uses it.

Maintainer note (not shipped): `names_used` in `check.toml` makes the answer name the bridge fact the skill is about; `grind` alone (after `unfold`) closes the goal through the library's own `UInt64` facts, which skips the step the lesson teaches.
