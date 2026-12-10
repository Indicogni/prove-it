<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-06-04 `tactics_deny` by id leaves a registry entry of the same kind, and the message points to a later lesson

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (engine). Not blocking: chapter 06 works around it. Recorded 2026-12-01 by the 06-04 lesson builder.

## Evidence

`chapters/06-quantifiers/exercises/04-ex1-name-a-witness/check.toml` first had `tactics_deny = ["decide", "trivial"]`. A learner answer `decide` for `big_member` (on a scratch copy of the course, `./prove --root <copy> check 06-04-ex1`) printed:

```text
policy: `decide` is not available yet at lesson 06-04: it is introduced in 23-05 (line 25, NameAWitness.big_member)
```

`decide` was introduced in 01-05, so the message is wrong, and it tells the learner to wait for chapter 23. Cause (`tools/Grade/Policy.lean`, `tacticProblem`): the deny filter removes the entry whose `id` is `decide`, but `decide-kernel` (id) has the same syntax kind `Lean.Parser.Tactic.decide` and stays; its predicate admits the plain shape, so the code takes the "introduced later" branch with that entry's lesson, 23-05. `trivial` has one entry and gives the right message ("`trivial` is not allowed in this exercise").

## What the chapter does now

The item denies both ids: `tactics_deny = ["decide", "decide-kernel", "trivial"]`. The message is then "`decide` is not allowed in this exercise".

## Request

When an item denies an entry by `id`, also treat every entry of the same kind as denied for the shapes the denied entry admits, or say "not allowed in this exercise" whenever any entry of that kind is denied. Any later item that writes `tactics_deny = ["decide"]` meets the same message.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved** with open-03-03-decide-deny-message (row 231).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
