<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Checkpoint 4, review: model answer

**The flaw.** `latest` reads the slot after the cursor, `succ r.next`. A write goes into `next` and then moves `next` on, so the reading written last sits in the slot *before* `next`, which is `pred r.next`. The slot after `next` is the one the write after next will overwrite: once the ring has gone round, it holds the second oldest reading, and the oldest sits at `next` itself. On a ring of 3 slots, after writing 1, 2 and 3, the readings sit in slots 0, 1 and 2, `next` is back at slot 0, and the teammate's `latest` reads slot 1, which holds 2, one write behind the newest. The display lags behind, and on a larger ring it lags further.

**Why the type did not catch it.** `Fin (n + 1)` carries one fact: the number is below `n + 1`. Every slot of the ring meets it, the wrong slot as much as the right one. An intrinsic design proves exactly the invariant its type states (lesson 40-05), and "in range" is not "the slot written last". The pull request turns "the kernel checks the type at every call" into "the code is right", which is the misconception the acceptance check exists to catch: the property that matters here is extrinsic, a theorem about `write` and `latest` together.

**Why the bench test passed.** The bench gauge has one slot, `n = 0`. Then `succ`, `pred` and the cursor all name slot 0, and every definition of `latest` that reads some slot reads the right one. A test on the smallest case left out the only cases where the definitions differ (lesson 12-04, inputs that tell a wrong version apart).

**Why the acceptance check was not redundant.** `latest_write` is false for the teammate's `latest` on every ring of two or more slots, and the teammate's "I could not get `simp` through it" was the proof telling them so. After the fix it closes in one line with the library's `pred_succ`: `simp [Ring.latest, Ring.write, pred_succ]`. The `if` in `write` compares `pred (succ r.next)` with `r.next`, `pred_succ` makes them equal, and the `if` takes its first branch.

**A fix that looks right and fails.** `r.slots r.next` reads the slot the next write goes to: on a ring that has not gone round it is empty (0 here), and on one that has, it holds the oldest reading. The hidden runs on rings of 3 and 5 slots refuse it.

**The review comment (three sentences).**

> `latest` reads `succ r.next`, the slot after the cursor, but `write` puts each reading at `next` and then moves on, so the newest reading is at `pred r.next`; on a 3-slot ring after writes 1, 2, 3 the display shows 2. The `Fin` index only proves that the slot exists, which every slot does, so the type could not tell the right slot from a wrong one; that is what `latest_write` states, and it was failing because it is false for this `latest`, not because of the `Fin` arithmetic. The one-slot bench gauge is the one ring where every slot is the same slot, so test on a ring of two or more slots, and treat an acceptance check you cannot prove as a possible bug before calling it redundant.

**What is still not proved.** `latest_write` covers the reading written last. The display might also show a history: "the `k`-th reading back" is a second statement, about `pred` applied `k` times, and it is the one a trend graph needs.
