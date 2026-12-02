<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 20-04-ex2 · model answer

**What I proved, and why the statement says what I meant.** For every two lists of entries `xs` and `ys`, summarizing the log `xs ++ ys` gives the same summary as summarizing each shard and merging the two. So a merge job that combines the summaries of two shards reports what one machine would have reported for the whole log, for every split, including the larger of the two `largest` values.

**Which hypothesis or definition, if changed, breaks it.** `Summary.merge`: if it took `largest` from the first shard only, `zero_merge` fails, and so does the theorem, at an empty first shard and a second shard whose first response has at least one byte. A `merge` that adds `1` to `requests` breaks it too. A `merge` that adds the two `largest` values does not break it: the theorem still holds, and `largest` then counts every byte. The theorem says the merge agrees with one pass over the whole log, not that `largest` is the largest.

**What this proof does not establish.** That the shards really are the two halves of the log the servers received: splitting the log, shipping the summaries and parsing are outside the statement. Nor anything about counters that overflow: `Nat` has no maximum, a 64-bit counter has one.

**The proof.** Two helper lemmas first: merging with the zero summary changes nothing (`0 + n = n`, and `max 0 n = n`), and merging is associative (`+` and `max` are). Then induction on the first shard: the empty case is `zero_merge`; in the step, unfolding `summarize` and the induction hypothesis leave the two ways of grouping three merges, which `merge_assoc` equates.

Maintainer notes: reference helpers `zero_merge` (simp only [Summary.zero, Summary.merge, Nat.zero_add, Nat.zero_max]) and `merge_assoc` (simp only [Summary.merge, Nat.add_assoc, Nat.max_assoc]); g1 as `examples/LogStat.lean`. Also passes: no helpers, `induction xs with | nil => simp [summarize, Summary.zero, Summary.merge] | cons x xs ih => simp [summarize, ih, Summary.merge, Summary.ofEntry]; omega` (a terminal `simp` and `omega`, which reads `max`). `search = true` while the list and `max` lemmas wait for rows (DECISIONS/open-20-04-constructs.md).
