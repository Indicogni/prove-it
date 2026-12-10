<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-20 A review whose flaw is a changed statement cannot lock that statement

Status: engine side triaged 2026-12-08, engine requests resolved 2026-12-08 (Mastery pre-flight) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking: the review ships with the workaround below. Recorded 2026-12-01 by the chapter 20 gate builder.

## Evidence

`chapters/20-programs-that-do-things/review/` (20-review) ships a teammate's theorem whose flaw is its statement: `dedupe_complete [LawfulBEq Job] (js) (j) (h : j ∈ js) : j ∈ dedupe js` takes an instance that cannot exist (`demos/JobById.lean` proves `¬ LawfulBEq Job`). The fix changes the statement to `∃ k ∈ dedupe js, k.id = j.id` and drops the instance. Following AUTHORING §7.6 (the exception for reviews whose flaw is a changed statement, DECISIONS/0006 #8), the GAP region starts at the theorem header and carries `-- @shipped`, so the starter holds the teammate's header and the solution the fixed one.

With `locked = ["dedupe_complete"]`, the starter itself fails its frame. On a scratch copy (`./prove --root <copy> check 20-review`, starter as shipped):

```text
starter state not as expected: you changed the statement of `dedupe_complete` (line 29); restore it from the original file
  statement-lock: statement was changed: expected `∀ (js : List DedupeJobs.Job) (j : DedupeJobs.Job), j ∈ js → ∃ k, k ∈ DedupeJobs.dedupe js ∧ k.id = j.id`, found `∀ [LawfulBEq DedupeJobs.Job] (js : List DedupeJobs.Job) (j : DedupeJobs.Job), j ∈ js → j ∈ DedupeJobs.dedupe js` …
```

So the first run prints the answer. DECISIONS/open-08-ai-statement-lock.md met the same behaviour (its shape 1) and chose shape 2, where the header is the same in starter and solution; that shape cannot hold a review whose flaw is the header itself.

## What the chapter does now

`20-review` has no `locked` key. The statement is pinned by the protected hidden fragment `solutions/chapters/20-programs-that-do-things/review/Hidden.lean` instead:

- `dedupe_keeps_every_id (js) (j) (h : j ∈ js) : ∃ k ∈ dedupe js, k.id = j.id := dedupe_complete js j h`, which fails unless the learner's `dedupe_complete` has that statement up to definitional unfolding, with the same explicit arguments in the same order and no instance argument;
- the witness `dedupe_complete_witness`, the theorem at the queue `[⟨7, 0⟩, ⟨7, 3⟩]`;
- a `#guard` on what `dedupe` keeps.

A course line below the region, `example := dedupe_complete [⟨7, 0⟩, ⟨7, 3⟩] ⟨7, 0⟩ List.mem_cons_self`, makes the starter fail with the flaw's own message (`expect = "error failed-to-synthesize"`) without printing the fixed statement. `witness_applies` was dropped, because `dev gen` requires its theorem to be in `locked`. The verdict line of a pass therefore lacks "checked by the kernel against the locked statement"; the hidden theorem is the lock.

## Request

For a GAP region marked `-- @shipped` that starts at a theorem header: in starter state, compare that theorem's statement with the shipped (starter) header, and compare it with the solution's only once the region's marker is gone. Then `locked = ["dedupe_complete"]` can return, and so can `witness_applies`. Until then the workaround above stands; restore table: add `locked = ["dedupe_complete"]` and `witness_applies = { dedupe_complete_witness = "dedupe_complete" }` to `chapters/20-programs-that-do-things/review/check.toml`, and keep the hidden theorem as a second check.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- **Resolved 2026-12-08** (`Gap.reconstructShippedHeaders`, `Prove.writeWorkspace`): while a file is in its starter state, a `-- @shipped` region that holds a declaration header is judged against the header the file ships; once the region's marker is gone the solution's statement is the lock. Checked on a scratch copy: with `locked = ["dedupe_complete"]` and `witness_applies = { dedupe_complete_witness = "dedupe_complete" }` added to `review/check.toml`, `./prove check 20-review` prints "starter state: as shipped, as expected (error failed-to-synthesize)" without the fixed statement, and `--reference` prints "goal met: pass, checked by the kernel against the locked statement … witnesses proved; hidden checks pass". The guard `#guard` in `Common/Gap.lean` pins the rule.
- Restore step (chapter 20): add the two keys above to `chapters/20-programs-that-do-things/review/check.toml` (the hidden theorem may stay as a second check), rerun the starter and `--reference`, and append "Chapter applied" here.
