---
id: 12-02-ex2
tier: core
minutes: 8
lesson: 12-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The worker pool

A teammate configured a worker pool with three rules: at least 10 workers, 4 cores for each worker, and at most 32 cores on the machine. They proved several theorems about the pool, and every one built green. That is the warning sign.

1. Prove `pool_rules_clash`: no pool meets all three rules, so the rules give `False`. Work out on paper first how many cores 10 workers need.
2. The pool moves to a machine with at most 64 cores. Prove `pool_fits`: under the corrected rules the pool has at most 16 workers, and the machine has at least 40 cores.
3. Write the witness `pool_fits_witness`. Its statement is the conclusion of `pool_fits` at one pool: read off the number of workers and cores, then apply `pool_fits` to them, with one `by decide` for each rule (`hMin`, `hCores`, `hMax`, in order). If a `decide` fails, those values break that rule; then the pool does not exist, and the corrected rules need another look. Say in `NOTES.md` what the witness shows about the corrected rules.

File: `chapters/12-honest-statements/exercises/02-ex2-worker-pool/WorkerPool.lean`

Done when: `./prove check 12-02-ex2` prints "goal met: pass".
