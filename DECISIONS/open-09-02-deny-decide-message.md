<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-09-02 A `decide` refused by `tactics_deny` is reported as "introduced in 23-05"

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: engine requests resolved 2026-12-01 by the engine owner ("Engine owner resolution", below; deferred items carry a line estimate); open (engine owner). Not blocking: the item grades correctly; only the wording misleads. Recorded 2026-12-01 by the 09-02 lesson builder.

## Evidence

Item `09-02-ex1` sets `tactics_deny = ["decide", "trivial"]` (`chapters/09-recursion-and-specs/exercises/02-ex1-build-a-derivation/check.toml`), because both prove `four_mem : 4 ∈ [2, 4, 9]` without the reading of `∈` the item practises. On a scratch copy (`.prove-out/scratch/09-02-sort/course`, patched as in `DECISIONS/open-09-registry.md` §3), with the last GAP of `SortedBuild.lean` answered by `right`, `rw [List.mem_cons]` and then either tactic, `./prove --root <scratch> check 09-02-ex1` prints:

```text
policy: `trivial` is not allowed in this exercise (line 46, SortedBuild.four_mem)
policy: `decide` is not available yet at lesson 09-02: it is introduced in 23-05 (line 45, SortedBuild.four_mem)
```

The `trivial` line is right. The `decide` line is wrong: plain `decide` is introduced in 03-01, and the learner has used it since. It looks as if, once the deny removes the plain `decide` entry, the policy falls through to the `decide +kernel` entry (23-05) of the same syntax kind and reports that one. `chapters/06-quantifiers/exercises/04-ex1-name-a-witness/check.toml` denies `decide` too and probably prints the same line.

## What the chapter does now

The item keeps the deny. Its README says that the check refuses `decide` and `trivial` in this exercise and why, so a learner who meets the "23-05" line has the right reason one file away.

## Request

When a tactic in `tactics_deny` matches, report it as denied ("`decide` is not allowed in this exercise"), before looking for another registry entry of the same kind.

## Engine owner resolution (2026-12-01, round 2)

Each engine request of this file, as answered by the engine owner. Deferred items carry the line estimate that owner ruling 0006 #24 requires; the engine measures 13,611 lines after this round (`AUDIT-LOG/engine.md`).

- **Request:** **Resolved** with open-03-03-decide-deny-message (row 231).

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Nothing engine-side open (checked 2026-12-08): every engine item of this file has its 2026-12-01 resolution above, none deferred; the "open (engine owner)" of the status line predates it.
