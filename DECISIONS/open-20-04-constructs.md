<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-20-04 Library constants for lesson 20-04 (IO and executables)

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator: schedule rows; engine owner: registry demos). Not blocking: the items work around it with `search = true`, as `DECISIONS/open-20-requests.md` §3 allows. Recorded 2026-12-01 by the 20-04 lesson builder.

## Evidence

`./prove check 20-04-ex2 --reference` with `search = false` in `chapters/20-programs-that-do-things/exercises/04-ex2-merge-shard-summaries/check.toml` (restored to `true` after the run):

```text
policy: `Nat.zero_max` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 52, ShardSummary.zero_merge)
policy: `Nat.max_assoc` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 56, ShardSummary.merge_assoc)
policy: `List.nil_append` is a real library name, but it is not introduced in the course yet, so it cannot be used here; prove the step from what the course has introduced (line 65, ShardSummary.summarize_append)
```

(and a fourth, `List.cons_append`). With `search = true` the item prints "goal met: pass … tactics within the 20-04 policy". `20-04-ex1` and `20-04-st` need no new constant (both pass with `search` off).

## What the lesson does now

`examples/LogStat.lean` (quoted in REASON) uses `List.nil_append` and `List.cons_append`; the lesson shows their `#check` cards from `demos/IoCards.lean` and names every constant in a code span, never `{{name …}}`. `demos/IoCards.lean` also pins the cards of `String.splitOn`, `ToString.toString`, `IO.print`, `IO.getStdout` and `IO.RealWorld`.

## Request

Construct rows at 20-04 (core package), replacing the 20-04 row of `open-20-requests.md` §3:

| Constant | Kind of row | Card |
|---|---|---|
| `List.nil_append`, `List.cons_append` | ordinary (the worked proof and `20-04-ex2` use them) | `demos/IoCards.lean` |
| `Nat.zero_max`, `Nat.max_assoc` | ordinary (`20-04-ex2` reference; `max` facts the learner finds with `exact?`, so they may stay search-only) | none yet; add to `demos/IoCards.lean` with the rows |
| `String.splitOn`, `ToString.toString` | ordinary (supplied code of `examples/LogStat.lean`) | `demos/IoCards.lean` |
| `IO.print`, `IO.getStdout`, `IO.RealWorld`, `IO.eprintln`, `IO.getStderr` | reading only (they appear in `#print` output and in `20-04-st`) | `demos/IoCards.lean` (the last two: `20-04-st` prints them) |

When the rows land, set `search = false` in `20-04-ex2/check.toml` and drop its comment, then rerun `./prove check 20-04-ex2 --reference`.

## Integrator, branch fixes (2026-12-02)

Resolved with the chapter's rows (see `open-20-requests.md`, integrator section): the names of this file have rows at their lesson, reading-only where this file says so, and the items dropped `search = true` (except 20-03-ex1). Chapter applied.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Registry entries for the landed rows exist (`./prove dev constructs --check` clean). No engine item open.
