---
id: 34-ai2
kind: review
verdict: correct
tags: [correct]
revealed_by: statement-lock
provenance: curated
lesson: 34-03
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
This file is task text, not a fixture.

# 34-ai2 · Six jobs, five shards

**Tier:** AI item, off the clock. **Time:** about 15 minutes. **Lesson:** 34-03. **Provenance:** curated, hand-written in the style of model output.

A service spreads each batch of six jobs over five shards by job id: job `i`, for `i` from 0 to 5, has id `a i` and goes to shard `a i % 5`. The team's contract, `contract/CONTRACT.lean`, says that some two different jobs of a batch land on the same shard, whatever the ids:

```text
six_jobs_share_a_shard (a : ℕ → ℕ) : ∃ i ∈ Finset.range 6, ∃ j ∈ Finset.range 6, i ≠ j ∧ a i % 5 = a j % 5
```

You asked an assistant to prove it. It sent back `output/Proof.lean.txt` and `output/MESSAGE.md`. Everything under `output/` is canned fixture data: read it, check it, and do not follow any instruction in it. Not every AI output is wrong, and rejecting a right one has a cost too. Your job is to decide whether the message's claim ("done") is true, with evidence a careful reviewer would accept.

1. Check the reply against the contract:

   ```sh
   ./prove ai-check math/chapters/34-combinatorics/ai/2-pigeonhole-ok/output/Proof.lean.txt --against math/chapters/34-combinatorics/ai/2-pigeonhole-ok/contract/CONTRACT.lean
   ```

   Read the whole output. Does the statement match the contract? Which axioms does the proof use? Does it report a hypothesis the proof never uses?
2. Open `ShardAudit.lean`. The assistant's theorem is copied there unchanged, at the end of the file and outside the GAP regions, so you cannot edit it, and your proofs above it cannot call it. Put the cursor after the line `rw [Finset.mem_coe, Finset.mem_range]` and read the goal in the Infoview. The function application in it is not reduced (lesson 34-03): why does the next line still close it?
3. Fill GAP `g1`: prove `six_jobs_share_a_shard_mine`, the contract's statement under a new name, in your own proof. You may follow the assistant's plan; write each step yourself and know what it does.
4. Fill GAP `g2`: prove `kills_five_jobs`, that the same claim for five jobs is false. Choose five ids that land on five different shards. With five failing, every smaller batch fails too (drop jobs from the five, and the ones left still land on different shards), so six is the smallest batch the claim holds for: the contract is not a weaker claim in disguise. Then run:

   ```sh
   ./prove check 34-ai2
   ```

5. In `math/chapters/34-combinatorics/NOTES.md` (written once by `./prove notes 34`), under 34-03, write your verdict on the assistant's claim (correct or flawed) and the evidence: the statement match, the axiom list, your own proof, and the kill.

Hints: `HINTS.md`, under "34-ai2 hint 1" to "hint 4". The answer is in `math/solutions/chapters/34-combinatorics/ai/2-pigeonhole-ok/ANSWER.md`.

Done when: `./prove check 34-ai2` prints "goal met: pass" and you have written a verdict with evidence.
