<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Both theorems of the contract are in `Returns.lean`.

`returns_add` is two rewrites. `returns_sub` goes `d` minutes on from `n + (c - d)`, which lands on `n + c` because `d ≤ c`, and then uses `hc` to come back to `n`.

The file elaborates with no errors, and every theorem of the contract has a proof. Ready to merge.
