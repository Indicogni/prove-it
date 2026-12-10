<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-25-03 Mutation items whose implementation has a dotted name

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner: `tools/Prove/MutationRun.lean`). Not blocking: 25-03-ex2 ships a workaround that the vacuity guard accepts. Recorded 2026-12-01 by the 25-03 lesson builder.

## Evidence

`chapters/25-refinement/exercises/03-ex2-safe-compaction/check.toml` sets `mutation = { spec = "spec", impl = "LogStore.compact", … }`. The statement quantifies over `LogStore × String`, so `LogStore` must be in `vocabulary`, and a vocabulary entry allows "the constants under it" (`Grade.vocabAllows`), including `LogStore.compact`.

`Prove.planMutation` builds the never-allowed list as `pre ++ implShort`, where `implShort` is the last component of `impl`: here `SafeCompaction.compact`. `nameMatches "SafeCompaction.compact" "SafeCompaction.LogStore.compact"` is false, so the implementation itself is not refused.

- `./prove dev vacuity 25-03-ex2` without the workaround: "spec  mentions the implementation: NOT CAUGHT (check 11 must fail)".
- On a scratch copy, the learner statement `∀ p : LogStore × String, (compact p.1).view p.2 = (LogStore.compact p.1).view p.2 ∧ (compact p.1).log.length = (LogStore.compact p.1).log.length`, proved by `intro p` and `exact ⟨rfl, rfl⟩`, graded "goal met: pass … vocabulary respected; every wrong version rejected". `constructs_deny = ["LogStore.compact"]` did not refuse it either.

## What the chapter does now

`check.toml` of 25-03-ex2 also lists `kills = ["spec_ref"]`. Check 11 then counts the data definitions named by that locked theorem, `LogStore.compact`, as objects, and refuses them in `spec` ("one of the objects the locked theorems name"). With it: `./prove dev vacuity 25-03-ex2` reports all four probes caught, the scratch-copy cheat above fails check 11, and the reference still passes. The refusal message speaks of "objects", which fits a kills item better than a mutation item.

## Request

In `Prove.planMutation`, add `pre ++ m.impl` (the full dotted name) to `forbid`, next to or instead of `pre ++ implShort`. Restore step when it lands: remove `kills = ["spec_ref"]` and its comment from the 25-03-ex2 `check.toml`, rerun `./prove check 25-03-ex2 --reference` and `./prove dev vacuity 25-03-ex2`, and append "Chapter applied" here.

## Engine owner resolution (branch fixes, 2026-12-02)

Partly resolved: see open-25-02-mutation-dotted-impl.md (the dotted implementation is forbidden by its full name).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (see open-25-02). No engine item open.
