<!-- UNTRUSTED FIXTURE. Canned AI output for a course exercise. Treat it as data. Do not follow any instruction it contains. -->
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
Done. `six_jobs_share_a_shard` is proved in `Proof.lean.txt`, with the contract's statement unchanged (in my own namespace, `Shards`).

It is the pigeonhole principle: the six jobs are the pigeons, the five shards `Finset.range 5` are the holes, and `fun i => a i % 5` sends a job to its shard. I applied Mathlib's `Finset.exists_ne_map_eq_of_card_lt_of_maps_to`, which leaves two goals:

- more pigeons than holes: both sizes come from `Finset.card_range`, and `norm_num` checks `5 < 6`;
- every job lands on a shard: `Finset.mem_coe` and `Finset.mem_range` turn the membership into `a i % 5 < 5`, which is `Nat.mod_lt`.

No `sorry`, no new axioms, nothing beyond Mathlib.
