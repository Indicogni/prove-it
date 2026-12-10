<!-- SPDX-License-Identifier: CC-BY-NC-SA-4.0 -->
# open-32-05 `show` is refused in math files that import Mathlib's style linter (engine owner)

Status: engine side triaged 2026-12-08, nothing engine-side open (verified) ("Engine owner triage (Mastery pre-flight, 2026-12-08)", below); earlier status: open; not blocking for 32-05 (its references use `change` or no restatement). Likely affects every math chapter. Recorded 2026-12-02 by the 32-05 builder.

## Evidence

Mathlib declares its own `show` syntax in `Mathlib/Tactic/Linter/Style.lean` (`elab (name := «show») (priority := high) "show " newType:term : tactic`, marked `@[tactic_alt Tactic.show]`), which runs the core `show` and adds an optional style lint. Any file whose imports reach that module (for example `Mathlib.Tactic.Common`, or `Mathlib.Tactic.Ring`) parses `show t` as `Mathlib.Linter.Style.show`, not `Lean.Parser.Tactic.show`, and check 12 refuses it:

```text
policy: `show 3600 / 3600 = 7199 / 3600` is unknown to the course registry (it is not a tactic this course teaches), so it cannot be used here
```

Reproduced on a scratch copy (`./prove --root <copy> check 32-05-ex1 --reference`) after adding `import Mathlib.Tactic.Common` to `SameHour.lean` and writing `show` in a GAP; and with `import Mathlib.Tactic.Ring` in `TriangleSet.lean` (32-mx). With `import Mathlib.Data.Set.Image` alone, `show` passes (32-01-st's reference uses it).

## What the chapter does now

32-mx's reference uses `change` (registered at 07-01) instead of `show`. The lesson still quotes `show 2 % 5 = 7 % 5` from the lead's `demos/QuotientParts.lean`, where demos are not policed; a learner who copies it into a file importing `Mathlib.Tactic.Common` is refused.

## Request

Register the syntax kind `Mathlib.Linter.Style.show` in `tools/registry/tactics.math.json` as the same tactic as `show` (04-04 on every path), or map `tactic_alt` kinds to the kind they stand for before the policy lookup.

## Also affected: 32-01-ex1 (fixer round 1, 2026-12-02)

The refusal reaches items that import only `Mathlib.Data.Set.Image` and `Mathlib.Algebra.Group.Nat.Even`. On a scratch copy, `32-01-ex1` with `show ∃ r, 14 = r + r` in GAP `g2` (then `exact ⟨7, rfl⟩`) printed: "policy: `show ∃ r, 14 = r + r` is unknown to the course registry (it is not a tactic this course teaches), so it cannot be used here (line 28, MultiplesInside.fourteen_mem)". So every chapter 32 item is affected, not only those that import `Mathlib.Tactic.Common` or `Mathlib.Tactic.Ring`.

**What the chapter does now.** The lessons, `CONCEPTS.md` and `HINTS.md` teach `change` (registered at 07-01) as the restating move: 32-05's read-the-error fix is `change 2 % 5 = 7 % 5`, and the worked recap in `CONCEPTS.md` uses `change 1 % 3 = 4 % 3` (`demos/RecapExamples.lean`). `demos/QuotientParts.lean` and `demos/QuotientInd.lean` were switched to `change` too, so the lab and the prose show the same move. `open-32-show-kind.md` and this file describe the same engine gap; when it is fixed, nothing in chapter 32 needs restoring.

## Engine owner resolution (branch fixes, 2026-12-02)

Resolved: see open-32-show-kind.md.

## Engine owner triage (Mastery pre-flight, 2026-12-08)

- Done (open-32-show-kind). No engine item open.
