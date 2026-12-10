<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-20-01 Constructs and engine notes from the 20-01 builder

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (integrator: §1; engine owner: §2). Not blocking beyond `DECISIONS/open-20-requests.md` §2, which stays the one blocking request for 20-01. Recorded 2026-12-01 by the 20-01 lesson builder.

## §1 Library constants and notation 20-01 shows (additions to open-20-requests §3)

**Evidence.** The lesson quotes, in `lean` fences outside folds, Lean output and lead demos that name these; none has a row in `generated/schedule.constructs.json` or an entry in `generated/constructs.core.json` (checked with a script over `entries[].name`):

| Name | Where | Kind of use |
|---|---|---|
| `forIn` (`ForIn.forIn`), `ForInStep`, `ForInStep.yield`, `ForInStep.done` | `#print` of `sumArr` and `firstOver`; `#check` cards in `demos/ForInCards.lean` | reading only (already in §3 of the lead's list) |
| `ForIn` (the class) | the general `#check forIn` card in `demos/ForInCards.lean` | reading only |
| `List.forM` | `demos/CannotMutate.lean`, quoted in REASON and CONCEPTS | reading only |
| `s!"…"` interpolation | `checkPorts` in `demos/LoopExits.lean`, quoted in REASON | reading only (02-06 showed it in a `:::preview`) |
| `Option.getD` | `#eval (firstOver …).getD 0 -- @at first` in `examples/LoopSteps.lean` (not quoted in the lesson) | example only |

None of the three graded items needs any of them: on a scratch copy with only the four syntax kinds of open-20-requests §2 added, `./prove --root <copy> check 20-01-ex1|ex2|st --reference` passed **without** `search = true` ("constructs within the 20-01 policy"), so the shipped `check.toml` files do not set it.

**What the chapter does now.** Prose writes the names as code spans; `#check` cards for `forIn`, `ForInStep.yield` and `ForInStep.done` are pinned in `demos/ForInCards.lean` (§3.7 rule 6).

**Request.** Reading-only rows at 20-01 for `ForIn`, `List.forM` and `s!` (or the integrator's ruling that quoted lead demos may show them), next to the lead's 20-01 row of §3.

## §2 A one-line GAP with its marker left reads as a starter

**Evidence.** On the scratch copy, `20-01-ex1` with the answer written on the placeholder line and the marker kept (`    if x > best then best := x -- GAP`) printed

```text
starter state not as expected: expected sorry PeakLoad.peakLoad, got pass
```

and not the marker message. The same answer split over two lines with the marker on the second printed "goal not met: your answers are in, but GAP markers are left" and "g1 still has its GAP marker; delete it when you have written your answer." (as 02-06-ex2 does). A region whose every line carries the marker counts as unanswered, so a one-line answer that keeps the marker is graded as an untouched starter whose outcome changed.

**What the chapter does now.** Nothing: the warm-up's GAP is one line by design, and the verdict is still not a pass. Each README says to delete the `sorry` and its marker.

**Request.** Engine owner: when a starter's outcome differs from `expect` and a region still carries its marker, print the marker message (or add it after the starter line).

## Integrator, branch fixes (2026-12-02)

Resolved with the chapter's rows (see `open-20-requests.md`, integrator section): the names of this file have rows at their lesson, reading-only where this file says so, and the items dropped `search = true` (except 20-03-ex1). Chapter applied.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- §2 done: a finished line that keeps its marker reports "g1 still has its GAP marker" (`Prove.Refine`, selftest row 276). Registry demos for the 20-01 row exist. No engine item open.
