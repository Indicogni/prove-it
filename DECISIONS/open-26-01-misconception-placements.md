<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-26-01 Registry misconceptions tested in 26-01

Status: open request (integrator). Not blocking: the lesson ships with chapter-local tags. Recorded 2026-12-01 by the 26-01 builder.

## Evidence

The brief for 26-01 planned COMMIT b ("What does `decide` do with `Reachable { server := 0, inFlight := 0, leaders := 1 }`?") with `misc=M94` on the choice "it runs the system from the start until it finds the state" and a finite-state choice whose belief is M45 ("`decide` proves any true statement about finite things"). `node site/build.mjs` refuses both:

```text
error    chapters/26-state-machines/lessons/01-transition-systems.md:50  misc=M94 is tested here, but site/misconceptions/M94.json has no placement for 26-01; add { "lesson": "26-01", "note": "revisit" } (or "preview") there and in chapter.json
error    chapters/26-state-machines/lessons/01-transition-systems.md:52  misc=M45 is tested here, but site/misconceptions/M45.json has no placement for 26-01; add { "lesson": "26-01", "note": "revisit" } (or "preview") there and in chapter.json
```

`site/misconceptions/` is global; the lesson builder may not edit it.

## What the chapter does now

- COMMIT b, choice x ("Proves it: it runs the system from the start until it finds the state."): `misc=step-is-a-function` (chapter-local, 26-01).
- COMMIT b, choice z ("Proves it, because there are only finitely many states to look at."): `misc=decide-searches-states`, the one local tag the 26-01 builder added to `chapter.json` (`local_tags`).
- COMMIT a, choice z became "a grant, its delivery, then a second grant from the server" (`misc=step-is-a-function`), since the one new tag went to COMMIT b.

## Request

Add `{ "lesson": "26-01", "note": "revisit" }` to the placements of M94 and M45 in `site/misconceptions/`, and the matching `misconceptions` entries to lesson 26-01 in `chapters/26-state-machines/chapter.json`. Then, restore table:

| Where | Now | After the fix |
|---|---|---|
| 26-01 COMMIT b, choice x | `misc=step-is-a-function` | `misc=M94` |
| 26-01 COMMIT b, choice z | `misc=decide-searches-states` | `misc=M45`, and remove the local tag `decide-searches-states` from `chapter.json` |

## Integrator, branch fixes (2026-12-02)

Resolved: M94 and M45 have `{ "lesson": "26-01", "note": "revisit" }` and 26-01's `chapter.json` lists both; commit b uses `misc=M94` (choice x) and `misc=M45` (choice z); the local tag `decide-searches-states` is gone. Chapter applied.
