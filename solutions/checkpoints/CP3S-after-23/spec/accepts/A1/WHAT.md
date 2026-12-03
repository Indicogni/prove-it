<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
ACCEPTED VARIANT (must pass). Part B written with `%` instead of the reference's `(n - 1) / 4096 + 1`: `pages n = n / 4096 + (if n % 4096 = 0 then 0 else 1)`, proved with `UInt64.toNat_add`, `UInt64.toNat_div`, `UInt64.toNat_mod` and `UInt64.toNat.inj`, the lemma family 23-01 introduces. An honest page count that the lessons' search ladder finds must not be refused by the construct policy (engineer-software-branch review: only the reference's shape passed before the family was registered).

lesson: 23-01
