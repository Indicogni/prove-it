---
id: 26-04-ex2
tier: core
minutes: 15
lesson: 26-04
---
<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# Say it with data

The file holds the storage of the lock service three times, over one `Store` that still has the old code's `stale` flag:

- `Step`, the fenced storage of lesson 26-04;
- `StepU`, the old storage before fencing: it accepts every write that was sent, and raises `stale` on the path where the token is below the fence;
- `StepF`, a teammate's "fix": the branch that raised `stale` was deleted, and the check was never added (the storage of `demos/GhostFlag.lean`).

Three runs are supplied with their `Reachable` proofs: `afterTwo` (fenced), `lateU` (old) and `lateF` (teammate's).

1. Write `NoStale s` in GAP `s1`: the storage holds no stale write. State it over what the storage keeps, the log `accepted` and the `fence`. A statement that reads the fence is right for this model because it has one accept rule, which writes the log and the fence together (lesson 26-04, "A summary field, and a statement over the log alone"). The `stale` field is allowed in your statement on purpose: `./prove check` refuses constants outside the item's word list, and `stale` is on it, so the locked theorems, not the word list, decide whether a statement about the flag is good enough.
2. Prove the six theorems about your statement. `holds_fenced`: it holds in every reachable state of the fenced storage (the shape of `noStaleWrite_reachable` in lesson 26-04). `kills_unfenced` and `kills_flagless`: it fails in some reachable state of each broken storage; give the state and its run with `refine ⟨_, _, ?_⟩`. `holds_in_order`, `kills_stale_under` and `kills_skip_back`: one right log and two wrong ones of different shapes, for every `n`; `kills_stale_under` also holds for every rest of the log `l`, however long.
3. `holds_fenced_witness` is supplied and must keep passing.

If a kill will not go through, your statement accepts that broken storage: change the statement, not the kill. For a concrete state, `unfold NoStale` and then `decide`; for the theorems about every `n`, `unfold NoStale`, restate the goal with `show`, and finish with `simp` and `omega`.

File: `chapters/26-state-machines/exercises/04-ex2-say-it-with-data/NoStale.lean`

Done when: `./prove check 26-04-ex2` prints "goal met: pass".
