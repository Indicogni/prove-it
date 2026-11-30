<!-- SPDX-License-Identifier: MIT -->
# Extractor golden tests (AUTHORING §8.4)

Owner: WORKER builder. One pair per case:

* `<Name>.lean`: a small file exercising one shape;
* `<Name>.golden.json`: the stable part of `prove-worker <Name>.lean --out …` (`Worker.Golden.project`:
  every field except the file and `.olean` paths, the toolchain hash, the heartbeat cap and the
  timing), rendered by `Worker.Golden.render` so that a diff names the record and field that changed.

| Case | Covers |
|---|---|
| `RwRules` | one `rwRule` step per rule, `rw … at h`, the closing `rfl` |
| `InductionAlts` | `induction` and `cases` alternatives (`alt` steps); `indexedMajor` on an indexed family |
| `Generalizing` | `induction … generalizing`: the quantified hypothesis in each case |
| `Bullets` | a kept `cdot` step, a bullet collapsed into its only step, nested bullets, `case`, `next` |
| `Calc` | one `calcStep` per link, with no goals; tactics inside a link's `by` |
| `Sorry` | `sorry` as a tactic and as a term; "declaration uses `sorry`" |
| `Failing` | failed steps (`after` empty), a failing `rw` rule and its `rw`, unsolved goals at `by`, an unknown identifier, a failure in a nested `by` and in `have … := by` |
| `Anchors` | `-- @at` anchors and `-- @safe`/`-- @choice` labels (one step per tagged line), a `first` alternative that never runs (still a tactic node), an anchor on a `have … := by` line, tactic shapes, `#eval` outputs at anchors |

Run from the repository root after `lake build`:

```
lake env lean --run tools/selftest/golden/run.lean            # compare; exit 1 and the first differing line per case
lake env lean --run tools/selftest/golden/run.lean --update   # rewrite every .golden.json after a deliberate change
```

`./prove dev selftest` calls `Worker.Golden.checkDir`. The extractor uses internal Lean APIs (InfoTree,
Frontend), so these tests are expected to fail loudly on a toolchain bump: review the diff, then update.

Not yet here: the Mathlib case (§8.4 asks for one Mathlib file). It needs a built Mathlib in `math/`,
which this checkout does not have yet; it lands as `math/…` once `lake exe cache get` has run in CI.
