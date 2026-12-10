<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-25 `./prove goals` with an anchor selector

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open (engine owner). Not blocking. Recorded 2026-12-02 by the chapter 25 fixer.

## Evidence

The read-the-state items of chapter 25 (`25-01-st`, `25-03-st`) tell the learner to read the state at an anchor. `./prove goals <file>` without `:<line>` prints only goal counts, and `./prove goals <file>:<line>` needs the line number, which the README cannot hand-type (it would go stale) and cannot take from `{{fact …}}` (READMEs are read in the terminal, where substitutions are not resolved).

## What the chapter does now

Each st README tells the learner to find the line with `grep -n '@at <anchor>' <file>` and then run `./prove goals <file>:<line>`.

## Request

Accept `./prove goals <file>@<anchor>` (the anchor written as `-- @at <anchor>` in the file), printing the same before/after block as `:<line>`. Restore step: replace the two-command recipe in the st READMEs of chapter 25 by the one command.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved: `./prove goals <file>@<anchor>` prints the before and after states of the step marked `-- @at <anchor>`, and `./prove goals <file> --anchors` prints every anchored step's.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (`./prove goals <file>@<anchor>`, `--anchors`). No engine item open.
