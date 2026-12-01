---
id: 07-05-ex2
tier: core
minutes: 8
lesson: 07-05
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The record address

A table stores records of `size` bytes one after another, starting at address `base`, so record `i` starts at `base + i * size`. Prove two facts about it.

1. `addr_two`: record `i + 2` starts two sizes after record `i`, `base + (i + 2) * size = base + i * size + 2 * size`. The `calc` chain's two links are written for you. In `g1`, spread the product `(i + 2) * size` with one library equation. In `g2`, the link is linear in the atom `i * size`, so the arithmetic tactic of this lesson closes it. Try that tactic in `g1` too, once, and read which atoms it lists.
2. `one_sent`: a queue holds `len` records, two more than the `done` records already sent (`hlen : len = done + 2`). After one more is sent, `len - 1` records are left, one more than `done`. The `-` is the truncated subtraction of `Nat`. Close it in `g3` with one tactic that uses `hlen`.

The check asks for a rewrite in `addr_two` and for `omega` in `one_sent`. A witness at the end of the file applies `one_sent` to concrete numbers. A math variant of the same skill is `07-05-ex2m`; do either.

The file is `chapters/07-equality/exercises/05-ex2-the-record-address/RecordAddressCore.lean`. Edit only the GAP regions.

Done when: `./prove check 07-05-ex2` prints "goal met: pass".
