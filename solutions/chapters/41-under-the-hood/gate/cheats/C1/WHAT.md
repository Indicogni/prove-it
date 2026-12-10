<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
States `add_comm` only for sums with zero, `add x zero = add zero x`, which is easier to prove than the README's statement and still carries the name.

Fails: the hidden check `add_comm_meaning`, which uses `add_comm x y` as a proof of `add x y = add y x` for every two integers; the weaker statement does not have that type.

lesson: 41-00
