<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
`Returns.lean` proves the two theorems of the contract.

`returns_add`: shift by `c`, then by `d`, with `Nat.add_assoc` to regroup. `returns_sub`: apply `hd` at `n + (c - d)`; since `d ≤ c`, `n + (c - d) + d` is `n + c` (`Nat.sub_add_cancel`), and `hc` brings that back to `n`.

No `sorry`, no declared axiom; the proofs rest on `propext` only.
