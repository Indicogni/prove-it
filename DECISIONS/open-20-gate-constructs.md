<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-20 Library constants used by Gate 20, its twin, the review and the AI item

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator). Not blocking: every item sets `search = true` (DECISIONS/open-20-requests.md §3). Recorded 2026-12-01 by the chapter 20 gate builder.

## Evidence

The reference solutions pass `./prove check … --reference` at lesson 20-05 with `search = true` ("tactics within the 20-05 policy"). The library constants their learner regions use, beyond those in DECISIONS/open-20-requests.md §3:

| Item | Constants not in §3 |
|---|---|
| `20-gate`, `20-gate-twin` | none beyond §3 (`List.foldl`, `List.foldl_append`) |
| `20-review` | `List.contains_iff_exists_mem_beq` (§3 lists it for 20-review), `List.mem_cons`, `List.mem_cons_self`, `List.mem_cons_of_mem` |
| `20-ai1` | `Array.foldl_toList`, `apply_ite` (§3, 20-05), `List.foldl_cons` (§3, 20-05) |

`List.mem_cons` is registered at 09-02 on the spine; `List.mem_cons_self` and `List.mem_cons_of_mem` are not registered anywhere (Gate 09's README says the course never introduces `List.mem_cons_self`).

## What the chapter does now

Each of the four items sets `search = true` with the comment "constants wait for DECISIONS/open-20-requests.md §3"; the gate READMEs say in plain words that the library facts are not yet in the course's list and that any real theorem of the library is accepted.

## Request

Add rows for `Array.foldl_toList` (20-05), `List.mem_cons_self` and `List.mem_cons_of_mem` (20-02 or 20-review), next to the §3 list. When every constant an item uses has a row, the item can drop `search = true`: the gate and twin need §3's 20-05 row only.

## Integrator, branch fixes (2026-12-02)

Resolved: `Array.foldl_toList` at 20-05; `List.mem_cons_self` and `List.mem_cons_of_mem` at 20-02 (not 09-02: Gate 09's mutant M6 and its README rely on check 12 refusing `List.mem_cons_self` there). `search = true` dropped from the gate, twin, review and 20-ai1; all pass. Chapter applied.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Registry entries for the landed rows exist. No engine item open.
