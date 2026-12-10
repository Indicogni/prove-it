<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-46: a construct refusal that names an empty lesson (engine owner; not blocking)

Status: resolved 2026-12-09 ("Integrator resolution (Mastery fixes, 2026-12-09)"). Recorded 2026-12-08 by the chapter 46 fixer (round 1).

## Evidence

On a scratch copy (`.prove-out/scratch/46-fix/copy/`, deleted after), the reference solution of `46-02-ex2` with one helper added in its `helpers` region,

```lean
/-- The source dimension. -/
abbrev sourceDim : ℕ := 3
```

and `./prove --root <copy> check 46-02-ex2` prints:

```text
policy: `abbrev sourceDim : ℕ := 3` (`abbrev`) is introduced in , a lesson that not every path through lesson 46-02 takes, so it cannot be used here (line 31, DiffsApi.sourceDim)
```

The lesson name between "introduced in" and the comma is empty. A learner reads it as a sentence with a word missing, and cannot tell which lesson to look for. `abbrev` has a registry entry and a schedule row on some path but not on `mastery-math`, which is presumably why the lookup returns nothing.

## What the chapter does now

Nothing in chapter 46 needs `abbrev`; the gate and 02-ex2 READMEs ask for no helpers (the gate README says to leave `helpers` empty).

## Request

When the introducing lesson is missing on the learner's path, say so: for example "`abbrev` is not introduced on the Mastery (mathematics) path, so it cannot be used here", or name the lesson where it is introduced on another path.

## Integrator resolution (Mastery fixes, 2026-12-09)

Resolved in check 12 (`Grade.notYet`): an introduction that is reading only on every row (`abbrev`, 21-02) is refused as "is shown in 21-02 for reading only: no exercise asks you to write it, so it cannot be used here"; a name introduced on some paths only names the lesson and the path that does not take it ("… so it cannot be used here: Mastery (mathematics) does not take it", and "your path, …," when it is the learner's). Selftest rows 340, 341.
