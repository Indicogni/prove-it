---
id: 25-03-ex1
tier: warm-up
minutes: 5
lesson: 25-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The log never grows

Compaction is supposed to make the write log shorter and leave every read alone. The file supplies the log, `compactLog`, `LogStore.compact` and the key lemma `replay_compactLog`, proved. Both statements below are locked; their proofs are yours.

1. In GAP `g1`, prove `compactLog_length`: for every list of kept keys `seen` and every log, `(compactLog seen log).length ≤ log.length`. The recursion changes `seen` on the way, so think about which variable the induction hypothesis must leave free.
2. In GAP `g2`, prove `view_compact`: `s.compact.view = s.view`. The two sides are functions of a key; compare them key by key, then use the supplied lemma with nothing kept yet.
3. Run `./prove check 25-03-ex1`.

File: `chapters/25-refinement/exercises/03-ex1-the-log-never-grows/LogNeverGrows.lean`

The check refuses `fun_induction`, `induction … using` and the generated principle `compactLog.induct` here: each would generalize the accumulator for you, and this item practises generalizing it by hand.

Done when: `./prove check 25-03-ex1` prints "goal met: pass".
