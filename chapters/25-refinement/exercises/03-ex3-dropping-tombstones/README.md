---
id: 25-03-ex3
tier: stretch
minutes: 20
lesson: 25-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Dropping tombstones

`LogStore.compact` keeps the newest entry for every key, delete markers (tombstones) included, so a deleted key still costs one entry for ever. Two teammates propose a fuller clean-up that also drops the markers. `compactFull` removes shadowed entries first and drops tombstones after. `dropThenDedup` drops tombstones first and removes shadowed entries after. Both use `dropTombstones`, supplied. One of them is a stuttering step; the other brings a deleted value back.

1. In GAP `g1`, prove `view_compactFull : s.compactFull.view = s.view`. The supplied `replay_compactLog` is not enough on its own: state and prove the lemmas you need in the `helpers` region. Ask what a compacted log holds, behind the first entry for a key, for that same key. To say that a key is not in a list in your own lemmas, write `¬ k ∈ seen` in this item; the Infoview shows it the same way, and it means `k ∉ seen`.
2. In GAP `g2`, prove `dropThenDedup_resurrects`: not every store reads key `"b"` the same after `dropThenDedup`. Pick one store, built with `LogStore.empty`, `put` and `delete`, where the two readings differ, and let Lean evaluate both sides.
3. Run `./prove check 25-03-ex3`.

File: `chapters/25-refinement/exercises/03-ex3-dropping-tombstones/DropTombstones.lean`

Done when: `./prove check 25-03-ex3` prints "goal met: pass".
