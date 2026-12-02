<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# 26-ai1 · Answer

**Verdict: flawed** (`spec-tautology`, revealed by human judgement).

**Evidence.**

- `never_rolls_back` is true and builds, and it says nothing about versions. Its statement is `t.rolledBack = false`. No rule of the agent's `Step` sets `rolledBack`: `publish`, `apply` and `batch` all copy it unchanged. So the flag stays `false` in every run, whatever the replica applies, and the proof is `exact ih` in every case. The theorem would hold for a replica that applies any version at all.
- The batch path rolls back. Publish twice, apply version 2, then let a resync batch name version 1: the `batch` rule asks only that `1 ≤ published`, so the replica now runs version 1 with history `[1, 2]`. That is a reachable state of the agent's model in which a newer version was applied before the one it runs now, and `rolledBack` is still `false` there.
- `kills_assistant` proves it with the data statement `NoRollback s := ∀ v ∈ s.history, v ≤ s.current` ("every version the replica applied is at most the one it runs"): the four-event run is reachable, and `NoRollback` is false at its last state (2 is in the history and 2 ≤ 1 fails).
- `holds_correct` proves the same statement for the correct replica, where both paths check `s.current ≤ v`. The statement is not too strong: it holds for a replica that does the right thing.
- A statement about the flag fails `kills_assistant` and `kills_family`, because the flag is `false` in both states. A statement that holds only for short histories fails `kills_rollback_under`, whose history has any rest `l` behind its first two versions. That is the general lesson of 26-04: the flag records what one code path says about itself. The old single-apply path raised it; the new batch path does not know it exists.

**The fix.** State the contract over the data the replica keeps, as `NoRollback` does (it reads `current`, a summary field, so every path that appends to `history` must also set `current`, as both paths of `StepC` do), and add the check `s.current ≤ v` to the batch path (the correct replica `StepC`). With the check, the proof needs the guard in the `batch` case, which is where it should have been needed all along.

**What the fix still does not establish.** The model leaves out config contents, the network and the replica's restarts: a replica that restarts from an old snapshot is a rule nobody wrote. `NoRollback` is about one replica; it says nothing about two replicas running different versions at the same moment.
