---
id: 25-02-ex2
tier: core
minutes: 8
lesson: 25-02
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# The push contract

The file holds the lesson's ring buffer: `RingBuf`, its abstraction function `view`, its representation invariant `Inv`, `RingBuf.push`, the model `Model.push`, and the square `view_push`, already proved. Write the contract every correct `push` must meet, so that each wrong version fails it.

1. In GAP `s1`, write `spec push` in this shape: `∀ p : RingBuf × Nat, p.1.Inv → …`, where `p.1` is the buffer and `p.2` the item. After the arrow, say two things: the buffer `push` returns satisfies `Inv`, and its `view` is the model's push of the old view. Write the `Inv` part first and join the two with `∧`: the check evaluates your statement on test buffers, and a buffer that breaks `Inv` is never read.
2. In GAP `g1`, prove `spec RingBuf.push`. `intro p h`, then `constructor`. The second half is `view_push`. For the first half, unfold `RingBuf.push` and split on its `if`. The full buffer comes back unchanged, so `h` closes that case. In the case with room, `omega` alone fails: it does not know that writing a slot with `set!` keeps the array's size. `grind`, given the definitions `RingBuf.Inv` and `RingBuf.cap` to unfold, knows the library's fact about the size after `set!` and closes it.
3. Run `./prove check 25-02-ex2`. The check decides your statement on buffers of capacity 1, 3 and 8 for wrong versions of `push`, a teammate's and some the course makes by one-line changes. If one survives, the report names it in a teammate's words: say more about the result.
4. Explore on your own: `./prove mutate chapters/25-refinement/exercises/02-ex2-the-push-contract/PushContract.lean --spec spec --impl RingBuf.push` makes one-line changes to `push` and decides your statement on each, over the list `inputs` in the file.

Your statement may use `Inv`, `view`, `cap`, `Model.push` and pairs (`p.1`, `p.2`), but not `RingBuf.push` itself: a contract that says "does what `RingBuf.push` does" judges nothing. Write the list side with `Model.push`; the item's vocabulary has no `++` or `if`, and `Model.push` already says what the list queue does. Both halves are needed. Two wrong versions among those the check tries give the right `view` and leave a buffer that breaks `Inv`, one on an empty buffer and one on a full buffer, so only the `Inv` half catches them; that half is also what lets the next operation's square apply. Other wrong versions misbehave only on an empty buffer, or only when `head` is slot 0, so a statement that excuses any of these cases lets them through.

File: `chapters/25-refinement/exercises/02-ex2-the-push-contract/PushContract.lean`

Done when: `./prove check 25-02-ex2` prints "goal met: pass".
