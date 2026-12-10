<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-41-05 Figure I60 still draws the comparator rung as "planned, not in force"

Status: resolved 2026-12-09 ("Integrator resolution (Mastery fixes, 2026-12-09)"). Recorded 2026-12-08 by the 41-05 lesson builder.

## Evidence

- `chapters/12-honest-statements/figures/I60-the-trust-ladder.svg`, the top card: `COMPARATOR` with the accent label "planned, not in force", and its `<desc>`: "planned, and not in force yet, because the course's sandbox command and its CI job are still being brought up".
- 12-05's prose says the same ("The planned top rung … this rung is not in force yet"; card `12-05-a`: "planned, not in force yet"; the `:::not-proved` and the deeper fold "Replay and the sandbox").
- On this pin the rung is built. `./prove help` lists `./prove check … --sandbox` ("after the check, each file that passed goes through `lake comparator` (bwrap) and prints "checked in a sandbox""); `./prove doctor` on the build machine prints "sandbox available: yes (`./prove check <ID> --sandbox` runs lake comparator here, and `lake check` can check an exported project)"; BUILDER-NOTES "Trust ladder (41-05)" and `DECISIONS/open-41-engine-requests.md` §2 record a sandboxed run of `05-01-ex1`.
- Figure I60 is placed in 12-05 and in 41-05 (`chapters/12-honest-statements/figures/figures.json`, `placements`).

## What the chapter does now

41-05 shows I60 unchanged and says, in the paragraph "Where the sandbox runs": "{{lesson 12-05}} drew this rung as planned, and figure I60 still marks it so; on this course's pin it is built, with those limits." The caption calls it "the trust ladder from 12-05". Nothing in 41-05 depends on the label.

## Request

1. Chapter 12: redraw I60's top card from "planned, not in force" to what is true on the pin, for example the accent label `--sandbox, or CI` and a muted line "Linux with user namespaces, else CI", and update its `<desc>`. Update 12-05's prose (the "Comparator" paragraph, card `12-05-a`, the `:::not-proved`, the deeper fold and the evidence table's `lake comparator (planned)` row) to match, keeping §8.6's honest wording.
2. When I60 changes, 41-05 drops the sentence above (the 41 owner, or the integrator, applies it; it is the only change needed).

## Chapter 41 resolution (fixer round 1, 2026-12-08)

41-05 now places its own variant, I60b, and the sentence "figure I60 still marks it so" is gone. Item 1 above stays a chapter 12 matter; item 2 is no longer needed. The placement clean-up is `open-41-figure-placements.md` §1.

## Integrator resolution (Mastery fixes, 2026-12-09)

Item 1 applied: I60's top card reads `--sandbox, or CI` and its `<desc>` describes the rung as built (a Linux host with user namespaces, else CI); 12-05's Comparator paragraph, evidence table, `:::not-proved`, deeper fold and card `12-05-a`, and chapter 12's CONCEPTS, now say so. The 31 gate READMEs and 26-05 that said the sandboxed rung was "still being brought up" are updated the same way.
