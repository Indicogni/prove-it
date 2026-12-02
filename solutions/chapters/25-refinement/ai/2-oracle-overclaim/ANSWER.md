<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 25-ai2 · Answer

**Verdict: flawed.** Tag: `tests-not-proof`. Revealed by: a person reading the generator.

**What the run establishes.** On every sequence the generator produced, the service gave the same replies as the model. That is a fact about those sequences. It says nothing about a sequence the generator cannot produce, and "verified" is a claim about every sequence.

**What the generator cannot produce.** `genReq seed i` names every key after its request number `i`: a put at request `i` writes `k{i}`, and a delete at request `i` removes `k{i}`. Request numbers never repeat in a test case, so a delete never targets a key that a put has written, and every tombstone in the log shadows nothing. The compaction bug of lesson 25-05 needs exactly that: a key written, then deleted, then a compaction (which drops the tombstone first and so lets the old write come back), then a read. One request alone cannot show it, because the bug is in a step that changes state, and only the steps that built the state make it visible (lesson 25-05). On the generator's sequences the bug is unreachable however many seeds run. The protected evidence `solutions/chapters/25-refinement/ai/2-oracle-overclaim/residue/GeneratorEvidence.lean` runs the generator from 1000 seeds at three lengths and finds no difference.

**The counterexample.** The reference `seq`:

```lean
def seq : List Req :=
  [Req.put "k1" "2", Req.del "k1", Req.compact, Req.get "k1"]
```

The model answers the last request "missing"; the implementation answers "found 2". Any `seq` that writes a key, deletes it, compacts and reads it is accepted. A sequence the generator could emit cannot pass the hidden check `differs seq`.

**What would have found it.** Draw keys from a small fixed set (two or three names), so that writes, deletes and reads of one key happen in one sequence. Lesson 25-05's driver does that with two keys and finds failures in sequences of 8 requests. A generator is a claim about which inputs matter; a review reads it like a statement.

**A three-sentence verdict.**

> Flawed: a million passing cases show only that the service agrees with the model on the sequences this generator makes, and the generator never deletes a key it has written, because every key is named after its own request. The compaction bug needs a write, a delete of the same key, a compaction and a read (`put k1 2`, `del k1`, `compact`, `get k1` gives "missing" from the model and "found 2" from the service), so it could not show in any number of runs. Keep the hand-written tests, draw keys from a small set so sequences revisit them, and say "no mismatch on the generated cases" instead of "verified".
