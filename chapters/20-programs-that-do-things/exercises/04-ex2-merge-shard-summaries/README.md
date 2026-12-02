---
id: 20-04-ex2
tier: core
minutes: 8
lesson: 20-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Merge shard summaries

The access log is too big for one machine, so it is split in two **shards**: the first part of the log goes to one server, the rest to another. Each server summarizes its shard, and a merge job combines the two summaries into one. The summary here keeps one more field than `logstat`'s: `largest`, the size of the largest single response, and the merge job takes the larger of the two. Is the merged summary the summary of the whole log, however the log was split?

1. Read `Summary.merge`, `Summary.ofEntry` and `summarize`. Each field of a merge is a sum, except `largest`, which is a `max`.
2. Prove `summarize_append` in GAP `g1`, by induction on the first shard, `xs`. Lesson 20-04 proves the same statement for `logstat`'s summary in `examples/LogStat.lean`; its proof uses two facts about `merge`.
3. Those two facts do not exist for this `Summary` yet. State them for this structure in the `helpers` region and prove them there. Name the one that says it does not matter which two summaries are merged first `merge_assoc`: the check looks for that name in your proof of `summarize_append`. Which property of `max` does each one need?
4. `exact?` (lesson 11-03) finds the library facts about `max` and about `++` that you need, if you ask it with the goal in front of you.

File: `chapters/20-programs-that-do-things/exercises/04-ex2-merge-shard-summaries/ShardSummary.lean`

Done when: `./prove check 20-04-ex2` prints "goal met: pass".
